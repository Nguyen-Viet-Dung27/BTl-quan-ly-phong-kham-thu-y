package com.petcare.model;

import java.time.LocalDateTime;

/**
 * Notification - in-app notification for any user.
 */
public class Notification {

    public enum Type { APPOINTMENT, INVOICE, REMINDER, SYSTEM, AI_SUGGESTION }

    private int id;
    private int userId;
    private String title;
    private String message;
    private Type type;
    private boolean isRead;
    private String linkUrl;
    private LocalDateTime createdAt;

    public Notification() {}

    public Notification(int userId, String title, String message, Type type, String linkUrl) {
        this.userId = userId;
        this.title = title;
        this.message = message;
        this.type = type;
        this.linkUrl = linkUrl;
        this.isRead = false;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public Type getType() { return type; }
    public void setType(Type type) { this.type = type; }

    public boolean isRead() { return isRead; }
    public void setRead(boolean read) { isRead = read; }

    public String getLinkUrl() { return linkUrl; }
    public void setLinkUrl(String linkUrl) { this.linkUrl = linkUrl; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public String getTypeIcon() {
        if (type == null) return "🔔";
        switch (type) {
            case APPOINTMENT:  return "📅";
            case INVOICE:      return "💰";
            case REMINDER:     return "⏰";
            case AI_SUGGESTION: return "🤖";
            default:           return "🔔";
        }
    }
}
