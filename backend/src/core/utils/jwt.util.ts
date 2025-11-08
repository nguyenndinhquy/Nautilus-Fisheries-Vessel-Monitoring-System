import jwt from 'jsonwebtoken';

// Define the structure of the JWT payload
export interface JwtPayload {
    userId: string;
    role: string;
    // Thêm các thuộc tính khác nếu cần, ví dụ: iat, exp
}

const JWT_SECRET = process.env.JWT_SECRET || 'your_access_secret_key_here'; // Nên là một chuỗi ngẫu nhiên, mạnh mẽ
const JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || 'your_refresh_secret_key_here'; // Nên là một chuỗi ngẫu nhiên, mạnh mẽ
const JWT_EXPIRES_IN = '1h'; // Access token hết hạn sau 1 giờ
const JWT_REFRESH_EXPIRES_IN = '7d'; // Refresh token hết hạn sau 7 ngày

export const generateToken = (payload: JwtPayload): string => {
	return jwt.sign(payload, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN }); // Ký payload với secret và thời gian hết hạn
};

export const generateRefreshToken = (payload: JwtPayload): string => {
	return jwt.sign(payload, JWT_REFRESH_SECRET, { expiresIn: JWT_REFRESH_EXPIRES_IN }); // Ký payload với refresh secret và thời gian hết hạn
};

export const verifyToken = (token: string): JwtPayload => {
	// Hàm này sẽ ném lỗi nếu token không hợp lệ hoặc hết hạn
	return jwt.verify(token, JWT_SECRET) as JwtPayload; // Ép kiểu kết quả về JwtPayload
};

export const verifyRefreshToken = (token: string): JwtPayload => {
	// Hàm này sẽ ném lỗi nếu token không hợp lệ hoặc hết hạn
	
	return jwt.verify(token, JWT_REFRESH_SECRET) as JwtPayload; // Ép kiểu kết quả về JwtPayload
};
