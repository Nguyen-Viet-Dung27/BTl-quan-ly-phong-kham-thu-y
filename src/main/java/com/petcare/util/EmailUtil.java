package com.petcare.util;

import java.util.Properties;
import java.util.logging.Logger;
import java.util.logging.Level;
import javax.mail.*;
import javax.mail.internet.*;

/**
 * Email utility - sends emails via Gmail SMTP.
 * For demo: logs instead of sending if credentials not set.
 */
public class EmailUtil {

    private static final Logger logger = Logger.getLogger(EmailUtil.class.getName());

    // Configure via environment or properties file for production
    private static final String FROM_EMAIL = System.getProperty("mail.from", "petcare.clinic@gmail.com");
    private static final String FROM_PASS  = System.getProperty("mail.password", "");
    private static final String SMTP_HOST  = "smtp.gmail.com";
    private static final int    SMTP_PORT  = 587;

    /**
     * Send an HTML email. Falls back to logging if no credentials.
     */
    public static boolean sendEmail(String toEmail, String subject, String htmlBody) {
        if (FROM_PASS.isEmpty()) {
            logger.info("[EMAIL MOCK] To: " + toEmail + " | Subject: " + subject);
            logger.info("[EMAIL MOCK] Body: " + htmlBody);
            return true; // mock success
        }

        try {
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", SMTP_HOST);
            props.put("mail.smtp.port", String.valueOf(SMTP_PORT));

            Session session = Session.getInstance(props, new Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(FROM_EMAIL, FROM_PASS);
                }
            });

            Message msg = new MimeMessage(session);
            msg.setFrom(new InternetAddress(FROM_EMAIL, "PetCare Clinic"));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            msg.setSubject(subject);
            msg.setContent(htmlBody, "text/html; charset=UTF-8");
            Transport.send(msg);
            logger.info("[EMAIL] Sent to: " + toEmail);
            return true;
        } catch (Exception e) {
            logger.log(Level.WARNING, "Failed to send email to: " + toEmail, e);
            return false;
        }
    }

    public static String buildAppointmentConfirmationEmail(String customerName, String petName,
            String doctorName, String appointmentDate) {
        return "<div style='font-family:Arial,sans-serif;max-width:600px;margin:auto;padding:20px;'>"
            + "<div style='background:linear-gradient(135deg,#667eea,#764ba2);padding:30px;border-radius:12px 12px 0 0;text-align:center;'>"
            + "<h1 style='color:white;margin:0;'>🐾 PetCare Clinic</h1></div>"
            + "<div style='background:#f9f9f9;padding:30px;border-radius:0 0 12px 12px;'>"
            + "<h2 style='color:#333;'>Xác nhận lịch khám</h2>"
            + "<p>Xin chào <strong>" + customerName + "</strong>,</p>"
            + "<p>Lịch khám của <strong>" + petName + "</strong> đã được đặt thành công!</p>"
            + "<div style='background:#fff;border:1px solid #e0e0e0;border-radius:8px;padding:20px;margin:20px 0;'>"
            + "<p><strong>📅 Ngày giờ:</strong> " + appointmentDate + "</p>"
            + "<p><strong>👨‍⚕️ Bác sĩ:</strong> " + doctorName + "</p>"
            + "<p><strong>🐾 Thú cưng:</strong> " + petName + "</p>"
            + "</div>"
            + "<p>Vui lòng đến đúng giờ. Cảm ơn bạn đã tin tưởng PetCare!</p>"
            + "<p style='color:#999;font-size:12px;'>Email tự động, vui lòng không reply.</p></div></div>";
    }
}
