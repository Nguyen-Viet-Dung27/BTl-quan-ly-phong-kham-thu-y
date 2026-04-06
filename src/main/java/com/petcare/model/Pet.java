package com.petcare.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Pet model - represents a patient's pet.
 */
public class Pet {

    private int id;
    private int ownerId;
    private String name;
    private String species;
    private String breed;
    private int age;
    private BigDecimal weight;
    private String photoUrl;
    private String notes;
    private boolean isActive;
    private LocalDateTime createdAt;

    // Joined field
    private String ownerName;

    public Pet() {}

    // Getters and setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getSpecies() { return species; }
    public void setSpecies(String species) { this.species = species; }

    public String getBreed() { return breed; }
    public void setBreed(String breed) { this.breed = breed; }

    public int getAge() { return age; }
    public void setAge(int age) { this.age = age; }

    public BigDecimal getWeight() { return weight; }
    public void setWeight(BigDecimal weight) { this.weight = weight; }

    public String getPhotoUrl() { return photoUrl; }
    public void setPhotoUrl(String photoUrl) { this.photoUrl = photoUrl; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public String getOwnerName() { return ownerName; }
    public void setOwnerName(String ownerName) { this.ownerName = ownerName; }

    public String getSpeciesEmoji() {
        if (species == null) return "🐾";
        String s = species.toLowerCase();
        if (s.contains("chó") || s.contains("dog")) return "🐶";
        if (s.contains("mèo") || s.contains("cat")) return "🐱";
        if (s.contains("thỏ") || s.contains("rabbit")) return "🐰";
        if (s.contains("chim") || s.contains("bird")) return "🐦";
        if (s.contains("cá") || s.contains("fish")) return "🐟";
        return "🐾";
    }
}
