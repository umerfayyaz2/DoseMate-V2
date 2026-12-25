package com.dosemate.v2.service;

import com.dosemate.v2.config.JwtUtils;
import com.dosemate.v2.dto.AuthDtos.*;
import com.dosemate.v2.entity.MedicationSchedule;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.exception.AppException;
import com.dosemate.v2.exception.ResourceNotFoundException;
import com.dosemate.v2.repository.DoseRecordRepository;
import com.dosemate.v2.repository.MedicationScheduleRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final MedicineRepository medicineRepository;
    private final MedicationScheduleRepository scheduleRepository;
    private final DoseRecordRepository doseRecordRepository;
    private final ScheduleGeneratorService scheduleGeneratorService;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtils jwtUtils;

    public AuthService(UserRepository userRepository,
                       MedicineRepository medicineRepository,
                       MedicationScheduleRepository scheduleRepository,
                       DoseRecordRepository doseRecordRepository,
                       ScheduleGeneratorService scheduleGeneratorService,
                       PasswordEncoder passwordEncoder,
                       JwtUtils jwtUtils) {
        this.userRepository = userRepository;
        this.medicineRepository = medicineRepository;
        this.scheduleRepository = scheduleRepository;
        this.doseRecordRepository = doseRecordRepository;
        this.scheduleGeneratorService = scheduleGeneratorService;
        this.passwordEncoder = passwordEncoder;
        this.jwtUtils = jwtUtils;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail().trim().toLowerCase())) {
            throw new AppException(HttpStatus.CONFLICT, "An account with this email already exists.");
        }

        User user = new User();
        user.setFullName(request.getFullName().trim());
        user.setEmail(request.getEmail().trim().toLowerCase());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setTimezone(request.getTimezone() != null && !request.getTimezone().isBlank() ? request.getTimezone().trim() : "UTC");
        user.setDateOfBirth(request.getDateOfBirth());
        user.setGender(request.getGender());
        user.setCountry(request.getCountry());

        User savedUser = userRepository.save(user);

        String token = jwtUtils.generateToken(savedUser.getId(), savedUser.getEmail(), savedUser.getFullName(), savedUser.getTimezone());
        return new AuthResponse(token, mapToDto(savedUser));
    }

    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail().trim().toLowerCase())
                .orElseThrow(() -> new AppException(HttpStatus.UNAUTHORIZED, "Invalid email or password."));

        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new AppException(HttpStatus.UNAUTHORIZED, "Invalid email or password.");
        }

        String token = jwtUtils.generateToken(user.getId(), user.getEmail(), user.getFullName(), user.getTimezone());
        return new AuthResponse(token, mapToDto(user));
    }

    public UserDto getCurrentUser(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));
        return mapToDto(user);
    }

    @Transactional
    public UserDto updateProfile(Long userId, UpdateProfileRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));

        user.setFullName(request.getFullName().trim());
        user.setDateOfBirth(request.getDateOfBirth());
        user.setGender(request.getGender());
        user.setCountry(request.getCountry());

        String newTimezone = request.getTimezone() != null && !request.getTimezone().isBlank()
                ? request.getTimezone().trim()
                : user.getTimezone();

        boolean timezoneChanged = !user.getTimezone().equals(newTimezone);
        if (timezoneChanged) {
            user.setTimezone(newTimezone);
            userRepository.save(user);

            // Timezone changed: Safely recalculate upcoming future PENDING doses only
            List<Medicine> medicines = medicineRepository.findByUserIdAndPausedFalse(userId);
            Instant now = Instant.now();
            for (Medicine med : medicines) {
                // Delete future pending doses only; history (TAKEN, SKIPPED, MISSED) is NEVER touched
                doseRecordRepository.deleteByMedicineIdAndStatusAndScheduledTimeAfter(med.getId(), "PENDING", now);
                scheduleRepository.findByMedicineId(med.getId()).ifPresent(schedule -> {
                    scheduleGeneratorService.generateDosesForMedicine(user, med, schedule, 7);
                });
            }
        } else {
            userRepository.save(user);
        }

        return mapToDto(user);
    }

    private UserDto mapToDto(User user) {
        return new UserDto(
                user.getId(),
                user.getFullName(),
                user.getEmail(),
                user.getTimezone(),
                user.getDateOfBirth(),
                user.getGender(),
                user.getCountry()
        );
    }
}
