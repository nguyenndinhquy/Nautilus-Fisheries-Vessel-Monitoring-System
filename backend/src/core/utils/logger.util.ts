import winston from 'winston';
import { config } from '../config';

interface LogContext {
  userId?: string;
  requestId?: string;
  [key: string]: any;
}

const devFormat = winston.format.combine(
  winston.format.colorize(),
  winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
  winston.format.errors({ stack: true }), 
  winston.format.printf(({ timestamp, level, message, stack, ...meta }) => {
    const context = meta.context ? JSON.stringify(meta.context) : '';
    const stackTrace = stack ? `\n${stack}` : '';
    return `${timestamp} ${level}: ${message} ${context}${stackTrace}`;
  })
);

const prodFormat = winston.format.combine(
  winston.format.timestamp(),
  winston.format.json()
);

const logger = winston.createLogger({
  level: config.NODE_ENV === 'development' ? 'debug' : 'info',
  format: config.NODE_ENV === 'development' ? devFormat : prodFormat,
  transports: [
    new winston.transports.Console(),
    // Trong production, bạn có thể thêm một transport để ghi ra file:
    // new winston.transports.File({ filename: 'error.log', level: 'error' }),
    // new winston.transports.File({ filename: 'combined.log' }),
  ],
});

export const logInfo = (message: string, context?: LogContext): void => {
  logger.info(message, { context });
};

export const logError = (
  message: string,
  error?: Error,
  context?: LogContext
): void => {
  // Winston tự động xử lý Error object
  logger.error(message, { error, context });
};

export const logWarn = (message: string, context?: LogContext): void => {
  logger.warn(message, { context });
};