import winston from 'winston';

const logger = winston.createLogger({
	level: 'info',
	format: winston.format.combine(
		winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }), 
		winston.format.colorize(), 
		winston.format.printf(({ timestamp, level, message, ...meta }) => {
			// Định dạng output
			let log = `${timestamp} [${level}]: ${message}`;

			const error = meta.error;
			if (error instanceof Error) {
				// Nếu là một Error object, in stack trace
				log += `\n${error.stack}`;
			} else if (error) {
				// Nếu là một đối tượng khác, in dưới dạng JSON
				log += `\n${JSON.stringify(error, null, 2)}`;
			}
			return log;
		})
	),
	transports: [
		// Gửi log ra console
		new winston.transports.Console(),
	],
});

export const logError = (message: string, error?: any) => {
	// Sử dụng logger để ghi lỗi, truyền đối tượng lỗi vào metadata
	logger.error(message, { error });
};

export const logInfo = (message: string) => {
	// Sử dụng logger để ghi thông tin
	logger.info(message);
};
