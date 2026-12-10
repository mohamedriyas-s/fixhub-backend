'use client';

import { useMutation } from '@tanstack/react-query';
import { ChevronDown, ChevronRight, LogOut, Settings, User } from 'lucide-react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import * as React from 'react';

import { apiClient } from '@/lib/api/client';
import { endpoints } from '@/lib/api/endpoints';
import { clearAdminSessionMarker } from '@/lib/auth/session';
import { cn } from '@/lib/utils';

import { NotificationDropdown } from './notification-dropdown';

const routeLabels: Record<string, string> = {
  '/': 'Dashboard',
  '/bookings': 'Bookings',
  '/technicians': 'Technicians',
  '/customers': 'Customers',
  '/categories': 'Categories',
  '/services': 'Services',
  '/service-areas': 'Service Areas',
  '/payments': 'Payments',
  '/reports': 'Reports',
  '/notifications': 'Notifications',
  '/settings': 'Settings',
  '/audit-logs': 'Audit Logs',
  '/profile': 'Profile',
};

function Breadcrumb() {
  const pathname = usePathname();
  const segments = pathname.split('/').filter(Boolean);

  if (segments.length === 0) {
    return <span className="text-sm font-semibold text-[#111827]">Dashboard</span>;
  }

  const crumbs: { label: string; href: string }[] = [{ label: 'HelpTab', href: '/' }];

  let acc = '';
  segments.forEach((seg) => {
    acc += `/${seg}`;
    const label = routeLabels[acc] ?? seg.charAt(0).toUpperCase() + seg.slice(1).replace(/-/g, ' ');
    crumbs.push({ label, href: acc });
  });

  return (
    <div className="flex items-center gap-1.5">
      {crumbs.map((crumb, i) => (
        <React.Fragment key={crumb.href}>
          {i > 0 && <ChevronRight className="h-3.5 w-3.5 text-[#9CA3AF]" />}
          <Link
            href={crumb.href}
            className={cn(
              'text-sm transition-colors',
              i === crumbs.length - 1
                ? 'font-semibold text-[#111827] hover:text-[#374151]'
                : 'text-[#6B7280] hover:text-[#111827] hover:underline',
            )}
          >
            {crumb.label}
          </Link>
        </React.Fragment>
      ))}
    </div>
  );
}

interface HeaderProps {
  onCommandPalette?: () => void;
}

export function Header(_props: HeaderProps) {
  const [menuOpen, setMenuOpen] = React.useState(false);
  const menuRef = React.useRef<HTMLDivElement>(null);

  React.useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(event.target as Node)) {
        setMenuOpen(false);
      }
    };
    const handleEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') setMenuOpen(false);
    };
    document.addEventListener('mousedown', handleClickOutside);
    document.addEventListener('keydown', handleEscape);
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
      document.removeEventListener('keydown', handleEscape);
    };
  }, []);

  const logoutMutation = useMutation({
    mutationFn: async () => {
      await apiClient.post(endpoints.auth.logout);
    },
    onSettled: () => {
      localStorage.removeItem('fixhub_admin_token');
      clearAdminSessionMarker();
      window.location.href = '/login?logout=1';
    },
  });

  return (
    <header className="flex h-14 items-center justify-between border-b border-[#E5E7EB] bg-white px-6">
      {/* Left — Breadcrumb */}
      <Breadcrumb />

      {/* Right — Actions */}
      <div className="flex items-center gap-2">
        {/* Notifications */}
        <NotificationDropdown />

        {/* Divider */}
        <div className="h-5 w-px bg-[#E5E7EB]" />

        {/* Profile Dropdown */}
        <div className="relative" ref={menuRef}>
          <button
            type="button"
            onClick={() => setMenuOpen((prev) => !prev)}
            aria-expanded={menuOpen}
            aria-haspopup="menu"
            className="flex items-center gap-2 rounded-lg px-2 py-1 text-left transition-colors hover:bg-[#F3F4F6]"
          >
            <div className="flex h-7 w-7 items-center justify-center rounded-full bg-[#1F2937] text-[11px] font-bold text-white">
              A
            </div>
            <div className="hidden sm:block">
              <div className="text-xs font-semibold text-[#111827]">Admin</div>
              <div className="text-[10px] text-[#9CA3AF]">admin@helptab.in</div>
            </div>
            <ChevronDown className="hidden h-3.5 w-3.5 text-[#6B7280] sm:block" />
          </button>

          {menuOpen && (
            <div
              role="menu"
              className="absolute right-0 z-50 mt-2 w-48 rounded-xl border border-[#E5E7EB] bg-white py-1.5 shadow-lg"
            >
              <Link
                href="/profile"
                role="menuitem"
                onClick={() => setMenuOpen(false)}
                className="flex items-center gap-2.5 px-3.5 py-2 text-sm text-[#374151] transition-colors hover:bg-[#F3F4F6]"
              >
                <User className="h-4 w-4 text-[#6B7280]" />
                <span>Profile</span>
              </Link>
              <Link
                href="/settings"
                role="menuitem"
                onClick={() => setMenuOpen(false)}
                className="flex items-center gap-2.5 px-3.5 py-2 text-sm text-[#374151] transition-colors hover:bg-[#F3F4F6]"
              >
                <Settings className="h-4 w-4 text-[#6B7280]" />
                <span>Settings</span>
              </Link>
              <div className="my-1 h-px bg-[#F3F4F6]" />
              <button
                type="button"
                role="menuitem"
                onClick={() => logoutMutation.mutate()}
                disabled={logoutMutation.isPending}
                className="flex w-full items-center gap-2.5 px-3.5 py-2 text-left text-sm text-[#DC2626] transition-colors hover:bg-[#FEF2F2] disabled:opacity-50"
              >
                <LogOut className="h-4 w-4" />
                <span>{logoutMutation.isPending ? 'Signing out...' : 'Sign out'}</span>
              </button>
            </div>
          )}
        </div>
      </div>
    </header>
  );
}
