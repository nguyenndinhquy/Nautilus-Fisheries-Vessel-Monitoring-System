import nodemailer from 'nodemailer';
// import { Twilio } from 'twilio'; // Bỏ comment nếu bạn muốn dùng Twilio

// --- CẤU HÌNH ---
// Lấy các biến này từ file .env của bạn
const {
  NODE_ENV,
  SENDGRID_API_KEY,
  TWILIO_ACCOUNT_SID,
  TWILIO_AUTH_TOKEN,
  TWILIO_PHONE_NUMBER,
  EMAIL_SENDER, // Email bạn dùng để gửi đi (ví dụ: 'no-reply@fvmms.com')
  FRONTEND_URL, // URL của app Flutter/Web (ví dụ: 'http://localhost:3000')
} = process.env;

// --- 1. Cấu hình Email (Nodemailer + SendGrid) ---
// Chúng ta dùng SendGrid transport cho nodemailer
const emailTransporter = nodemailer.createTransport({
  host: 'smtp.sendgrid.net',
  port: 587,
  secure: false, // true for 465, false for other ports
  auth: {
    user: 'apikey', // Bắt buộc là 'apikey' với SendGrid
    pass: SENDGRID_API_KEY, // API Key của bạn
  },
});

/**
 * Gửi Email đặt lại mật khẩu
 */
export const sendPasswordResetEmail = async (
  toEmail: string,
  username: string,
  resetToken: string,
) => {
  // 1. Tạo đường link mà người dùng sẽ bấm vào
  // Quan trọng: Link này phải trỏ về app Frontend của bạn
  const resetUrl = `${FRONTEND_URL}/reset-password?token=${resetToken}`;

  // 2. Nội dung Email (HTML)
  const htmlBody = `
    <div style="font-family: Arial, sans-serif; line-height: 1.6;">
      <h2>Yêu cầu Đặt lại Mật khẩu FVMMS</h2>
      <p>Chào ${username},</p>
      <p>Chúng tôi nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn. Vui lòng bấm vào đường link bên dưới để tạo mật khẩu mới:</p>
      <p style="text-align: center;">
        <a href="${resetUrl}" 
           style="background-color: #007bff; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">
           Đặt lại mật khẩu
        </a>
      </p>
      <p>Đường link này sẽ hết hạn sau 1 giờ.</p>
      <p>Nếu bạn không yêu cầu điều này, vui lòng bỏ qua email này.</p>
      <p>Trân trọng,<br>Đội ngũ FVMMS</p>
    </div>
  `;

  // 3. Gửi mail
  try {
    await emailTransporter.sendMail({
      from: `FVMMS Admin <${EMAIL_SENDER}>`,
      to: toEmail,
      subject: 'Yêu cầu Đặt lại Mật khẩu FVMMS',
      html: htmlBody,
    });
    console.log(`[Notification] Đã gửi email reset pass đến: ${toEmail}`);
  } catch (error) {
    console.error(`[Notification] Lỗi khi gửi email đến ${toEmail}:`, error);
    // Ném lỗi để service gọi nó có thể xử lý
    throw new Error('Không thể gửi email. Vui lòng thử lại sau.');
  }
};

// --- 2. Cấu hình SMS (Twilio) (Tùy chọn) ---
// const twilioClient = new Twilio(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN);

/**
 * Gửi SMS OTP đặt lại mật khẩu (Tốn phí)
 * (Lưu ý: Logic này thường dùng Mã OTP 6 số, không phải token dài)
 */
export const sendPasswordResetSms = async (toPhone: string, otp: string) => {
  // Đảm bảo số điện thoại có mã quốc gia (ví dụ: +84...)
  const formattedPhone = toPhone.startsWith('+') ? toPhone : `+84${toPhone.substring(1)}`;

  try {
    // await twilioClient.messages.create({
    //   body: `[FVMMS] Mã OTP đặt lại mật khẩu của bạn là: ${otp}. Mã có hiệu lực trong 10 phút.`,
    //   from: TWILIO_PHONE_NUMBER, // Số Twilio của bạn
    //   to: formattedPhone,
    // });
    // console.log(`[Notification] Đã gửi SMS reset pass đến: ${formattedPhone}`);

    // Giả lập cho đỡ tốn tiền
    console.log(`[Notification] Giả lập gửi SMS đến ${formattedPhone}: Mã OTP là ${otp}`);
  } catch (error) {
    console.error(`[Notification] Lỗi khi gửi SMS đến ${formattedPhone}:`, error);
    throw new Error('Không thể gửi SMS. Vui lòng thử lại sau.');
  }
};
