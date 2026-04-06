package com.petcare.model;

import java.math.BigDecimal;

/**
 * DoctorProfile - additional info for users with DOCTOR role.
 */
public class DoctorProfile {

    private int id;
    private int userId;
    private String specialization;
    private String bio;
    private int experienceYears;
    private BigDecimal consultationFee;
    private BigDecimal rating;

    // Joined fields from users table
    private String fullName;
    private String email;
    private String phone;
    private String avatarUrl;
    private boolean isActive;

    public DoctorProfile() {}

    // Getters and setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getSpecialization() { return specialization; }
    public void setSpecialization(String specialization) { this.specialization = specialization; }

    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }

    public int getExperienceYears() { return experienceYears; }
    public void setExperienceYears(int experienceYears) { this.experienceYears = experienceYears; }

    public BigDecimal getConsultationFee() { return consultationFee; }
    public void setConsultationFee(BigDecimal consultationFee) { this.consultationFee = consultationFee; }

    public BigDecimal getRating() { return rating; }
    public void setRating(BigDecimal rating) { this.rating = rating; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAvatarUrl() { return avatarUrl; }
    public void setAvatarUrl(String avatarUrl) { this.avatarUrl = avatarUrl; }

    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }

    public String getRatingStars() {
        if (rating == null) return "⭐⭐⭐⭐⭐";
        int stars = rating.intValue();
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < stars; i++) sb.append("⭐");
        return sb.toString();
    }
}
