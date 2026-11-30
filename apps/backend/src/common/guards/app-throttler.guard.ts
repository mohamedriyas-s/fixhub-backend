import { Injectable } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';

/**
 * Custom ThrottlerGuard that tracks rate limits by both client IP and
 * normalized email (when present in the request body) or authenticated userId.
 *
 * This prevents one user's OTP/login attempts from exhausting the rate limit
 * for other users/apps behind the same NAT/Wi-Fi or reverse proxy IP.
 */
@Injectable()
export class AppThrottlerGuard extends ThrottlerGuard {
  protected async getTracker(req: Record<string, any>): Promise<string> {
    const ip =
      (Array.isArray(req.ips) && req.ips.length > 0 ? req.ips[0] : req.ip) ||
      req.socket?.remoteAddress ||
      'unknown-ip';

    const rawEmail = req.body?.email;
    if (typeof rawEmail === 'string' && rawEmail.trim().length > 0) {
      return `${ip}:${rawEmail.trim().toLowerCase()}`;
    }

    const userId = req.user?.userId;
    if (typeof userId === 'string' && userId.length > 0) {
      return `${ip}:user:${userId}`;
    }

    return String(ip);
  }
}
