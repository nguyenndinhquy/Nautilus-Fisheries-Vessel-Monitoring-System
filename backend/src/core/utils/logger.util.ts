import { config } from '../config';

interface LogContext {
    userId?: string;
    requestId?: string;
    [key: string]: any;
}

export const logInfo = (message: string, context?: LogContext): void => {
    const timestamp = new Date().toISOString();
    const logData = {
        level: 'INFO',
        timestamp,
        message,
        ...(context && { context })
    };
    
    if (config.NODE_ENV === 'development') {
        console.log(`[${timestamp}] INFO: ${message}`, context || '');
    } else {
        console.log(JSON.stringify(logData));
    }
};

export const logError = (message: string, error?: Error, context?: LogContext): void => {
    const timestamp = new Date().toISOString();
    const logData = {
        level: 'ERROR',
        timestamp,
        message,
        ...(error && { 
            error: {
                name: error.name,
                message: error.message,
                stack: error.stack
            }
        }),
        ...(context && { context })
    };
    
    if (config.NODE_ENV === 'development') {
        console.error(`[${timestamp}] ERROR: ${message}`, error || '', context || '');
    } else {
        console.error(JSON.stringify(logData));
    }
};

export const logWarn = (message: string, context?: LogContext): void => {
    const timestamp = new Date().toISOString();
    const logData = {
        level: 'WARN',
        timestamp,
        message,
        ...(context && { context })
    };
    
    if (config.NODE_ENV === 'development') {
        console.warn(`[${timestamp}] WARN: ${message}`, context || '');
    } else {
        console.warn(JSON.stringify(logData));
    }
};