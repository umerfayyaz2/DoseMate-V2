package com.dosemate.v2.controller;

import com.dosemate.v2.dto.DoseDtos.*;
import com.dosemate.v2.security.CustomUserDetails;
import com.dosemate.v2.service.DoseService;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.List;

@RestController
@RequestMapping("/api/v1/doses")
public class DoseController {

    private final DoseService doseService;

    public DoseController(DoseService doseService) {
        this.doseService = doseService;
    }

    @GetMapping("/today")
    public ResponseEntity<List<DoseRecordResponse>> getTodayDoses(@AuthenticationPrincipal CustomUserDetails userDetails) {
        List<DoseRecordResponse> doses = doseService.getTodayDoses(userDetails.getId());
        return ResponseEntity.ok(doses);
    }

    @PostMapping("/{id}/take")
    public ResponseEntity<ActionDoseResponse> takeDose(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                       @PathVariable Long id) {
        ActionDoseResponse response = doseService.takeDose(userDetails.getId(), id);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/{id}/skip")
    public ResponseEntity<ActionDoseResponse> skipDose(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                       @PathVariable Long id) {
        ActionDoseResponse response = doseService.skipDose(userDetails.getId(), id);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/{id}/undo-take")
    public ResponseEntity<ActionDoseResponse> undoTake(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                       @PathVariable Long id) {
        ActionDoseResponse response = doseService.undoTake(userDetails.getId(), id);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/{id}/undo-skip")
    public ResponseEntity<ActionDoseResponse> undoSkip(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                       @PathVariable Long id) {
        ActionDoseResponse response = doseService.undoSkip(userDetails.getId(), id);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/history")
    public ResponseEntity<List<DoseRecordResponse>> getHistory(
            @AuthenticationPrincipal CustomUserDetails userDetails,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant startDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant endDate) {
        List<DoseRecordResponse> history = doseService.getHistory(userDetails.getId(), status, startDate, endDate);
        return ResponseEntity.ok(history);
    }

    @PutMapping("/{id}/status")
    public ResponseEntity<DoseRecordResponse> updateDoseStatus(
            @AuthenticationPrincipal CustomUserDetails userDetails,
            @PathVariable Long id,
            @RequestBody StatusUpdateRequest request) {
        DoseRecordResponse updated = doseService.updateDoseStatus(userDetails.getId(), id, request.getStatus());
        return ResponseEntity.ok(updated);
    }
}
