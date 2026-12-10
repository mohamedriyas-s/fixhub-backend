'use client';

import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { AxiosError } from 'axios';
import * as React from 'react';
import { toast } from 'sonner';

import { Avatar, Button, Card, CardContent, CardHeader, CardTitle, Input } from '@/components/ui';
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
        <CardContent className="space-y-4">
          <p className="text-sm text-[#6B7280]">
            Password management is handled via OTP-based authentication. Use the login screen to
            re-authenticate.
          </p>
          <Button
            variant="danger"
            onClick={() => {
              localStorage.removeItem('fixhub_admin_token');
              clearAdminSessionMarker();
              window.location.href = '/login?logout=1';
            }}
          >
            Sign Out All Sessions
          </Button>
        </CardContent>
      </Card>
    </div>
  );
}
