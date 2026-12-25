package com.dosemate.v2.controller;

import com.dosemate.v2.dto.AuthDtos.UpdateProfileRequest;
import com.dosemate.v2.dto.AuthDtos.UserDto;
import com.dosemate.v2.security.CustomUserDetails;
import com.dosemate.v2.service.AuthService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/user")
public class UserController {

    private final AuthService authService;

    public UserController(AuthService authService) {
        this.authService = authService;
    }

    @GetMapping("/profile")
    public ResponseEntity<UserDto> getProfile(@AuthenticationPrincipal CustomUserDetails userDetails) {
        UserDto profile = authService.getCurrentUser(userDetails.getId());
        return ResponseEntity.ok(profile);
    }

    @PutMapping("/profile")
    public ResponseEntity<UserDto> updateProfile(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                 @Valid @RequestBody UpdateProfileRequest request) {
        UserDto updated = authService.updateProfile(userDetails.getId(), request);
        return ResponseEntity.ok(updated);
    }
}
