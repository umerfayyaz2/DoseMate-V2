package com.dosemate.v2.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

public class AuthDtos {

    public static class RegisterRequest {
        @NotBlank(message = "Full name is required")
        private String fullName;

        @NotBlank(message = "Email is required")
        @Email(message = "Email must be valid")
        private String email;

        @NotBlank(message = "Password is required")
        @Size(min = 6, message = "Password must be at least 6 characters")
        private String password;

        private String timezone = "UTC";
        private LocalDate dateOfBirth;
        private String gender;
        private String country;

        public RegisterRequest() {}

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName != null ? fullName.trim() : null; }

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email != null ? email.trim() : null; }

        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }

        public String getTimezone() { return timezone; }
        public void setTimezone(String timezone) { this.timezone = timezone; }

        public LocalDate getDateOfBirth() { return dateOfBirth; }
        public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }

        public String getGender() { return gender; }
        public void setGender(String gender) { this.gender = gender; }

        public String getCountry() { return country; }
        public void setCountry(String country) { this.country = country; }
    }

    public static class LoginRequest {
        @NotBlank(message = "Email is required")
        @Email(message = "Email must be valid")
        private String email;

        @NotBlank(message = "Password is required")
        private String password;

        public LoginRequest() {}

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email != null ? email.trim() : null; }

        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }
    }

    public static class UserDto {
        private Long id;
        private String fullName;
        private String email;
        private String timezone;
        private LocalDate dateOfBirth;
        private String gender;
        private String country;

        public UserDto() {}

        public UserDto(Long id, String fullName, String email, String timezone, LocalDate dateOfBirth, String gender, String country) {
            this.id = id;
            this.fullName = fullName;
            this.email = email;
            this.timezone = timezone;
            this.dateOfBirth = dateOfBirth;
            this.gender = gender;
            this.country = country;
        }

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName != null ? fullName.trim() : null; }

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email != null ? email.trim() : null; }

        public String getTimezone() { return timezone; }
        public void setTimezone(String timezone) { this.timezone = timezone; }

        public LocalDate getDateOfBirth() { return dateOfBirth; }
        public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }

        public String getGender() { return gender; }
        public void setGender(String gender) { this.gender = gender; }

        public String getCountry() { return country; }
        public void setCountry(String country) { this.country = country; }
    }

    public static class AuthResponse {
        private String token;
        private UserDto user;

        public AuthResponse() {}

        public AuthResponse(String token, UserDto user) {
            this.token = token;
            this.user = user;
        }

        public String getToken() { return token; }
        public void setToken(String token) { this.token = token; }

        public UserDto getUser() { return user; }
        public void setUser(UserDto user) { this.user = user; }
    }

    public static class UpdateProfileRequest {
        @NotBlank(message = "Full name cannot be blank")
        private String fullName;
        private String timezone;
        private LocalDate dateOfBirth;
        private String gender;
        private String country;

        public UpdateProfileRequest() {}

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName; }

        public String getTimezone() { return timezone; }
        public void setTimezone(String timezone) { this.timezone = timezone; }

        public LocalDate getDateOfBirth() { return dateOfBirth; }
        public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }

        public String getGender() { return gender; }
        public void setGender(String gender) { this.gender = gender; }

        public String getCountry() { return country; }
        public void setCountry(String country) { this.country = country; }
    }
}
