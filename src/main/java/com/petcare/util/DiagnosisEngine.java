package com.petcare.util;


import com.petcare.model.MedicalRecord;
import com.petcare.model.Pet;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

/**
 * Rule-based AI Diagnosis Engine.
 * Analyzes symptoms, medical history, and pet data to provide suggestions.
 */
public class DiagnosisEngine {

    // Symptom → Possible disease mappings
    private static final Map<String, List<String>> SYMPTOM_DISEASE_MAP = new HashMap<>();
    // Disease → Recommended services
    private static final Map<String, List<String>> DISEASE_SERVICE_MAP = new HashMap<>();
    // Species → Vaccination schedule (days interval)
    private static final Map<String, Map<String, Integer>> VACCINE_SCHEDULE = new HashMap<>();

    static {
        // Symptom mappings (Vietnamese keywords)
        addSymptomMapping("bỏ ăn,ói,nôn,tiêu chảy,phân lỏng", "Rối loạn tiêu hóa / Viêm dạ dày ruột");
        addSymptomMapping("ho,khó thở,thở nhanh,chảy nước mũi,sốt", "Nhiễm trùng hô hấp / Viêm phổi");
        addSymptomMapping("ngứa,rụng lông,gãi,da đỏ,vảy", "Viêm da / Dị ứng / Ký sinh trùng ngoài");
        addSymptomMapping("uống nhiều nước,tiểu nhiều,giảm cân", "Tiểu đường / Bệnh thận");
        addSymptomMapping("mắt đỏ,chảy dịch mắt,mờ mắt", "Viêm kết mạc / Bệnh mắt");
        addSymptomMapping("đi khập khiễng,đau khớp,sưng chân", "Viêm khớp / Chấn thương cơ xương");
        addSymptomMapping("lờ đờ,yếu,mệt mỏi,không hoạt động", "Có thể nhiều bệnh - cần khám tổng quát");
        addSymptomMapping("bụng to,chướng bụng", "Ký sinh trùng / Tích dịch / Tắc ruột");
        addSymptomMapping("co giật,run rẩy", "Rối loạn thần kinh / Hạ đường huyết");

        // Disease → Services
        DISEASE_SERVICE_MAP.put("Rối loạn tiêu hóa / Viêm dạ dày ruột",
            List.of("Khám nội khoa", "Xét nghiệm phân", "Truyền dịch", "Siêu âm bụng"));
        DISEASE_SERVICE_MAP.put("Nhiễm trùng hô hấp / Viêm phổi",
            List.of("Khám nội khoa", "Chụp X-quang ngực", "Xét nghiệm máu", "Kháng sinh điều trị"));
        DISEASE_SERVICE_MAP.put("Viêm da / Dị ứng / Ký sinh trùng ngoài",
            List.of("Khám da liễu", "Test dị ứng", "Tắm thuốc trị ký sinh", "Thuốc kháng histamine"));
        DISEASE_SERVICE_MAP.put("Tiểu đường / Bệnh thận",
            List.of("Xét nghiệm máu toàn diện", "Xét nghiệm nước tiểu", "Siêu âm thận", "Khám nội khoa"));
        DISEASE_SERVICE_MAP.put("Viêm kết mạc / Bệnh mắt",
            List.of("Khám mắt chuyên sâu", "Thuốc nhỏ mắt kháng sinh", "Kiểm tra áp lực mắt"));
        DISEASE_SERVICE_MAP.put("Viêm khớp / Chấn thương cơ xương",
            List.of("Chụp X-quang xương khớp", "Khám ngoại khoa", "Vật lý trị liệu", "Giảm đau chống viêm"));

        // Vaccine schedules (days between doses)
        Map<String, Integer> dogVaccines = new HashMap<>();
        dogVaccines.put("Vaccine 7 bệnh (chó)", 365);
        dogVaccines.put("Vaccine Dại (Rabisin)", 365);
        dogVaccines.put("Vaccine Leptospirosis", 365);
        VACCINE_SCHEDULE.put("Chó", dogVaccines);
        VACCINE_SCHEDULE.put("Dog", dogVaccines);

        Map<String, Integer> catVaccines = new HashMap<>();
        catVaccines.put("Vaccine 3 mũi (mèo)", 365);
        catVaccines.put("Vaccine Dại (Rabisin)", 365);
        VACCINE_SCHEDULE.put("Mèo", catVaccines);
        VACCINE_SCHEDULE.put("Cat", catVaccines);
    }

    private static void addSymptomMapping(String symptomsStr, String disease) {
        String[] symptoms = symptomsStr.split(",");
        for (String s : symptoms) {
            SYMPTOM_DISEASE_MAP.computeIfAbsent(s.trim(), k -> new ArrayList<>()).add(disease);
        }
    }

    /**
     * Diagnose based on symptom text input.
     * @return List of possible conditions
     */
    public static List<String> diagnose(String symptomsInput) {
        List<String> results = new ArrayList<>();
        if (symptomsInput == null || symptomsInput.isEmpty()) return results;

        String lower = symptomsInput.toLowerCase();
        for (Map.Entry<String, List<String>> entry : SYMPTOM_DISEASE_MAP.entrySet()) {
            if (lower.contains(entry.getKey())) {
                for (String disease : entry.getValue()) {
                    if (!results.contains(disease)) results.add(disease);
                }
            }
        }
        return results;
    }

    /**
     * Get recommended services for a given diagnosis.
     */
    public static List<String> getRecommendedServices(String diagnosis) {
        return DISEASE_SERVICE_MAP.getOrDefault(diagnosis, List.of("Khám tổng quát", "Xét nghiệm cơ bản"));
    }

    /**
     * Get all recommended services for multiple diagnoses.
     */
    public static List<String> getAllRecommendedServices(List<String> diagnoses) {
        List<String> services = new ArrayList<>();
        for (String d : diagnoses) {
            List<String> s = getRecommendedServices(d);
            for (String svc : s) {
                if (!services.contains(svc)) services.add(svc);
            }
        }
        return services;
    }

    /**
     * Check if a pet needs vaccination based on medical history.
     * @param pet The pet
     * @param lastVaccineDate The date of last vaccination (null if never)
     * @return List of vaccine reminders
     */
    public static List<String> getVaccineReminders(Pet pet, LocalDate lastVaccineDate) {
        List<String> reminders = new ArrayList<>();
        if (pet == null || pet.getSpecies() == null) return reminders;

        Map<String, Integer> schedule = VACCINE_SCHEDULE.get(pet.getSpecies());
        if (schedule == null) return reminders;

        for (Map.Entry<String, Integer> entry : schedule.entrySet()) {
            if (lastVaccineDate == null) {
                reminders.add(entry.getKey() + " (Chưa có lịch sử tiêm)");
            } else {
                long daysSince = ChronoUnit.DAYS.between(lastVaccineDate, LocalDate.now());
                if (daysSince >= entry.getValue() - 30) { // warn 30 days before due
                    reminders.add(entry.getKey() + " (Đến hạn tiêm nhắc - " + daysSince + " ngày kể từ lần cuối)");
                }
            }
        }
        return reminders;
    }

    /**
     * Analyze medical history to generate AI suggestions.
     */
    public static List<String> analyzeMedicalHistory(List<MedicalRecord> records, Pet pet) {
        List<String> suggestions = new ArrayList<>();
        if (records == null || records.isEmpty()) {
            suggestions.add("Chưa có lịch sử khám. Nên đưa thú cưng đi kiểm tra sức khỏe tổng quát lần đầu.");
            return suggestions;
        }

        // Check for recurring conditions
        Map<String, Integer> conditionCount = new HashMap<>();
        for (MedicalRecord r : records) {
            if (r.getDiagnosis() != null && !r.getDiagnosis().isEmpty()) {
                conditionCount.merge(r.getDiagnosis(), 1, Integer::sum);
            }
        }
        for (Map.Entry<String, Integer> e : conditionCount.entrySet()) {
            if (e.getValue() >= 2) {
                suggestions.add("⚠️ " + e.getKey() + " tái phát " + e.getValue() + " lần. Nên theo dõi đặc biệt.");
            }
        }

        // Check follow-up appointments
        for (MedicalRecord r : records) {
            if (r.getFollowUpDate() != null) {
                long daysUntil = ChronoUnit.DAYS.between(LocalDate.now(), r.getFollowUpDate());
                if (daysUntil >= 0 && daysUntil <= 7) {
                    suggestions.add("📅 Lịch tái khám trong " + daysUntil + " ngày (từ chẩn đoán: " + r.getDiagnosis() + ")");
                } else if (daysUntil < 0) {
                    suggestions.add("❗ Đã quá hạn tái khám " + Math.abs(daysUntil) + " ngày - vui lòng đặt lịch mới");
                }
            }
        }

        // Pet age-based suggestions
        if (pet != null && pet.getAge() > 7) {
            suggestions.add("🔬 Thú cưng trên 7 tuổi nên khám sức khỏe tổng quát 6 tháng/lần.");
        }

        if (suggestions.isEmpty()) {
            suggestions.add("✅ Thú cưng có lịch sử sức khỏe tốt. Duy trì lịch khám định kỳ hàng năm.");
        }

        return suggestions;
    }
}
