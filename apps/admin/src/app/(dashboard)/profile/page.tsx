'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { AxiosError } from 'axios';
import * as React from 'react';
import { toast } from 'sonner';

import {
  Avatar,
  Button,
  Card,
  CardContent,
  CardHeader,
  CardTitle,
  Input,
  PasswordInput,
} from '@/components/ui';
import { apiClient } from '@/lib/api/client';
import { endpoints } from '@/lib/api/endpoints';
import { clearAdminSessionMarker } from '@/lib/auth/session';
import type { User } from '@/lib/types';
import { formatDate } from '@/lib/utils';

export default function ProfilePage() {
  const queryClient = useQueryClient();
  const { data: me } = useQuery({
    queryKey: ['me'],
    queryFn: async () => {
      const { data } = await apiClient.get<{ data: User }>(endpoints.auth.me);
      return data.data;
    },
  });

  const [name, setName] = React.useState('');
  const [phone, setPhone] = React.useState('');
  const [email, setEmail] = React.useState('');

  React.useEffect(() => {
    if (me) {
      setName(me.name ?? '');
      setPhone(me.phone ?? '');
      setEmail(me.email ?? '');
    }
  }, [me]);

  const saveMutation = useMutation({
    mutationFn: async () => {
      const { data } = await apiClient.patch<{ data: User }>(endpoints.users.me, {
        name: name.trim(),
        phone: phone.trim() === '' ? null : phone.trim(),
        email: email.trim(),
      });
      return data.data;
    },
    onSuccess: (updated) => {
      queryClient.setQueryData(['me'], updated);
      queryClient.invalidateQueries({ queryKey: ['me'] });
      toast.success('Profile saved');
    },
    onError: (err: AxiosError<{ message?: string }>) => {
      const msg = err.response?.data?.message || 'Failed to save profile';
      toast.error(msg);
    },
  });

  const [currentPassword, setCurrentPassword] = React.useState('');
  const [newPassword, setNewPassword] = React.useState('');
  const [confirmPassword, setConfirmPassword] = React.useState('');

  const changePasswordMutation = useMutation({
    mutationFn: async () => {
      const { data } = await apiClient.post(endpoints.auth.adminChangePassword, {
        currentPassword,
        newPassword,
      });
      return data;
    },
    onSuccess: () => {
      toast.success('Password updated. Please sign in again.');
      localStorage.removeItem('fixhub_admin_token');
      clearAdminSessionMarker();
      window.location.href = '/login';
    },
    onError: (err: AxiosError<{ message?: string }>) => {
      const msg = err.response?.data?.message || 'Failed to update password';
      toast.error(msg);
    },
  });

  const logoutAllMutation = useMutation({
    mutationFn: async () => {
      await apiClient.post(endpoints.auth.logout);
    },
    onSettled: () => {
      localStorage.removeItem('fixhub_admin_token');
      clearAdminSessionMarker();
      window.location.href = '/login?logout=1';
    },
  });

  const handleChangePassword = (e: React.FormEvent) => {
    e.preventDefault();
    if (newPassword.length < 8) {
      toast.error('New password must be at least 8 characters');
      return;
    }
    if (newPassword !== confirmPassword) {
      toast.error('New passwords do not match');
      return;
    }
    changePasswordMutation.mutate();
  };

  const handleSave = () => {
    saveMutation.mutate();
  };

  return (
    <div className="space-y-5 fade-in max-w-2xl">
      <div>
        <h1 className="text-xl font-bold text-[#111827]">Profile</h1>
        <p className="mt-0.5 text-sm text-[#6B7280]">Your account information and preferences</p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Personal Information</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex items-center gap-4">
            <Avatar name={me?.name} size="lg" />
            <div>
              <p className="font-semibold text-[#111827]">{me?.name ?? 'Admin'}</p>
              <p className="text-sm text-[#9CA3AF]">
                {me?.role} · Joined {me?.createdAt ? formatDate(me.createdAt) : '—'}
              </p>
            </div>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <Input
              label="Full Name"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Your name"
            />
            <Input
              label="Phone"
              value={phone}
              onChange={(e) => setPhone(e.target.value)}
              placeholder="+919876543210"
            />
            <Input
              label="Email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              type="email"
              placeholder="admin@helptab.in"
            />
            <Input label="Role" value={me?.role ?? 'ADMIN'} disabled />
          </div>
          <div className="flex justify-end">
            <Button onClick={handleSave} disabled={saveMutation.isPending}>
              {saveMutation.isPending ? 'Saving...' : 'Save Changes'}
            </Button>
          </div>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
          <CardTitle>Security</CardTitle>
        </CardHeader>
        <CardContent className="space-y-6">
          <form onSubmit={handleChangePassword} className="space-y-4">
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
              <div className="sm:col-span-2">
                <PasswordInput
                  label="Current Password"
                  value={currentPassword}
                  onChange={(e) => setCurrentPassword(e.target.value)}
                  placeholder="Enter current password"
                  required
                />
              </div>
              <PasswordInput
                label="New Password"
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                placeholder="Minimum 8 characters"
                required
              />
              <PasswordInput
                label="Confirm New Password"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                placeholder="Re-enter new password"
                required
              />
            </div>
            <div className="flex justify-end">
              <Button type="submit" loading={changePasswordMutation.isPending}>
                Update Password
              </Button>
            </div>
          </form>

          <div className="border-t border-[#E5E7EB] pt-4 flex items-center justify-between gap-4">
            <p className="text-sm text-[#6B7280]">
              Sign out from this browser and invalidate all active sessions on other devices.
            </p>
            <Button
              variant="danger"
              loading={logoutAllMutation.isPending}
              onClick={() => logoutAllMutation.mutate()}
            >
              Sign Out All Sessions
            </Button>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
