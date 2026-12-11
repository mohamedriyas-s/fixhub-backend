export interface JwtPayload {
  sub: string; // userId
  phone: string | null;
  role: string;
  iat?: number;
  exp?: number;
}

export interface AuthenticatedUser {
  userId: string;
  phone: string | null;
  role: string;
}
