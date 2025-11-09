import jwt, {
  JsonWebTokenError,
  TokenExpiredError,
  VerifyOptions,
  SignOptions
} from 'jsonwebtoken';
import {
  JWT_SECRET,
  JWT_REFRESH_SECRET,
  JWT_EXPIRES_IN,
  JWT_REFRESH_EXPIRES_IN
} from '../config';
import AppError from '../errors/AppError';
import { logWarn } from './logger.util';

export interface JwtPayload {
  userId: string;
  role: string;
  [key: string]: unknown;
}

interface TokenMeta extends JwtPayload {
  iat: number;
  exp: number;
}

type TokenType = 'access' | 'refresh';

const secrets: Record<TokenType, string> = {
  access: JWT_SECRET,
  refresh: JWT_REFRESH_SECRET
};

const defaults: Record<TokenType, string> = {
  access: JWT_EXPIRES_IN,
  refresh: JWT_REFRESH_EXPIRES_IN
};

const mapJwtError = (error: unknown, type: TokenType): AppError => {
  if (error instanceof TokenExpiredError) {
    return new AppError(
      type === 'refresh' ? 'Refresh token đã hết hạn' : 'Token đã hết hạn',
      401
    );
  }
  if (error instanceof JsonWebTokenError) {
    return new AppError(
      type === 'refresh' ? 'Refresh token không hợp lệ' : 'Token không hợp lệ',
      401
    );
  }
  return new AppError(
    type === 'refresh' ? 'Lỗi xác thực refresh token' : 'Lỗi xác thực token',
    401
  );
};

const signToken = (
  payload: JwtPayload,
  type: TokenType,
  options?: SignOptions
): string => {
  const finalOptions: SignOptions = {
    ...options,
    expiresIn: options?.expiresIn ?? defaults[type] as any,
  };
  return jwt.sign(payload, secrets[type], finalOptions);
};

const verifyTokenInternal = (
  token: string,
  type: TokenType,
  options?: VerifyOptions
): TokenMeta => {
  try {
    return jwt.verify(token, secrets[type], options) as TokenMeta;
  } catch (error) {
    logWarn('JWT verification failed', { type, reason: (error as Error)?.message });
    throw mapJwtError(error, type);
  }
};

export const generateToken = (
  payload: JwtPayload,
  options?: SignOptions
): string => signToken(payload, 'access', { ...options, expiresIn: options?.expiresIn ?? JWT_EXPIRES_IN as any });

export const generateRefreshToken = (
  payload: JwtPayload,
  options?: SignOptions
): string => signToken(payload, 'refresh', { ...options, expiresIn: options?.expiresIn ?? JWT_REFRESH_EXPIRES_IN as any });

export const generateTokenPair = (
  payload: JwtPayload,
  overrides?: {
    accessExpiresIn?: string;
    refreshExpiresIn?: string;
    accessOptions?: SignOptions;
    refreshOptions?: SignOptions;
  }
): { accessToken: string; refreshToken: string } => {
  const accessOptions: SignOptions = { ...overrides?.accessOptions };
  if (overrides?.accessExpiresIn) {
    accessOptions.expiresIn = overrides.accessExpiresIn as any;
  }

  const refreshOptions: SignOptions = { ...overrides?.refreshOptions };
  if (overrides?.refreshExpiresIn) {
    refreshOptions.expiresIn = overrides.refreshExpiresIn as any;
  }

  const accessToken = generateToken(payload, accessOptions);
  const refreshToken = generateRefreshToken(payload, refreshOptions);

  return { accessToken, refreshToken };
};

export const verifyToken = (
  token: string,
  ignoreExpiration = false
): TokenMeta => verifyTokenInternal(token, 'access', { ignoreExpiration });

export const verifyRefreshToken = (
  token: string,
  ignoreExpiration = false
): TokenMeta => verifyTokenInternal(token, 'refresh', { ignoreExpiration });

export const decodeToken = <T extends TokenMeta = TokenMeta>(token: string): T | null => {
  const decoded = jwt.decode(token);
  if (!decoded || typeof decoded !== 'object') return null;
  return decoded as T;
};

export const isTokenExpired = (token: string): boolean => {
  const decoded = decodeToken(token);
  if (!decoded?.exp) return true;
  return decoded.exp * 1000 < Date.now();
};
