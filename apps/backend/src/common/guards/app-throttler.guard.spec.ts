import { Reflector } from '@nestjs/core';
import { ThrottlerStorageService } from '@nestjs/throttler';

import { AppThrottlerGuard } from './app-throttler.guard';

describe('AppThrottlerGuard', () => {
  let guard: AppThrottlerGuard;

  beforeEach(() => {
    guard = new AppThrottlerGuard(
      [{ ttl: 60000, limit: 3 }],
      new ThrottlerStorageService(),
      new Reflector(),
    );
  });

  const getTracker = (req: Record<string, any>) =>
    (guard as unknown as { getTracker(r: Record<string, any>): Promise<string> }).getTracker(req);

  it('tracks by both IP and normalized email when email is in body', async () => {
    const trackerA = await getTracker({
      ip: '203.0.113.10',
      body: { email: '  Customer@Example.com ' },
    });
    const trackerB = await getTracker({
      ip: '203.0.113.10',
      body: { email: 'tech@example.com' },
    });

    expect(trackerA).toBe('203.0.113.10:customer@example.com');
    expect(trackerB).toBe('203.0.113.10:tech@example.com');
    expect(trackerA).not.toBe(trackerB);
  });

  it('produces distinct trackers for same email on different IPs', async () => {
    const tracker1 = await getTracker({
      ip: '203.0.113.10',
      body: { email: 'user@example.com' },
    });
    const tracker2 = await getTracker({
      ip: '198.51.100.5',
      body: { email: 'user@example.com' },
    });

    expect(tracker1).not.toBe(tracker2);
  });

  it('falls back to IP + userId when authenticated without body email', async () => {
    const tracker = await getTracker({
      ip: '203.0.113.10',
      body: {},
      user: { userId: 'user-123' },
    });

    expect(tracker).toBe('203.0.113.10:user:user-123');
  });

  it('falls back to IP when neither email nor userId is present', async () => {
    const tracker = await getTracker({
      ip: '203.0.113.10',
      body: {},
    });

    expect(tracker).toBe('203.0.113.10');
  });
});
