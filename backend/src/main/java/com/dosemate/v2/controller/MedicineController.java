package com.dosemate.v2.controller;

import com.dosemate.v2.dto.MedicineDtos.*;
import com.dosemate.v2.security.CustomUserDetails;
import com.dosemate.v2.service.MedicineService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/medicines")
public class MedicineController {

    private final MedicineService medicineService;

    public MedicineController(MedicineService medicineService) {
        this.medicineService = medicineService;
    }

    @GetMapping
    public ResponseEntity<List<MedicineResponse>> getMedicines(@AuthenticationPrincipal CustomUserDetails userDetails) {
        List<MedicineResponse> medicines = medicineService.getMedicines(userDetails.getId());
        return ResponseEntity.ok(medicines);
    }

    @PostMapping
    public ResponseEntity<MedicineResponse> createMedicine(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                           @Valid @RequestBody MedicineRequest request) {
        MedicineResponse created = medicineService.createMedicine(userDetails.getId(), request);
        return new ResponseEntity<>(created, HttpStatus.CREATED);
    }

    @GetMapping("/{id}")
    public ResponseEntity<MedicineResponse> getMedicineById(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                            @PathVariable Long id) {
        MedicineResponse medicine = medicineService.getMedicineById(userDetails.getId(), id);
        return ResponseEntity.ok(medicine);
    }

    @PutMapping("/{id}")
    public ResponseEntity<MedicineResponse> updateMedicine(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                           @PathVariable Long id,
                                                           @Valid @RequestBody MedicineRequest request) {
        MedicineResponse updated = medicineService.updateMedicine(userDetails.getId(), id, request);
        return ResponseEntity.ok(updated);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteMedicine(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                              @PathVariable Long id) {
        medicineService.deleteMedicine(userDetails.getId(), id);
        return ResponseEntity.ok(Map.of("message", "Medicine deleted successfully. Historical dose records preserved."));
    }

    @PutMapping("/{id}/pause")
    public ResponseEntity<MedicineResponse> pauseMedicine(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                          @PathVariable Long id) {
        MedicineResponse paused = medicineService.pauseMedicine(userDetails.getId(), id);
        return ResponseEntity.ok(paused);
    }

    @PutMapping("/{id}/resume")
    public ResponseEntity<MedicineResponse> resumeMedicine(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                           @PathVariable Long id) {
        MedicineResponse resumed = medicineService.resumeMedicine(userDetails.getId(), id);
        return ResponseEntity.ok(resumed);
    }

    @PostMapping("/{id}/refill")
    public ResponseEntity<InventoryDto> refillInventory(@AuthenticationPrincipal CustomUserDetails userDetails,
                                                        @PathVariable Long id,
                                                        @Valid @RequestBody RefillRequest request) {
        InventoryDto inventory = medicineService.refillInventory(userDetails.getId(), id, request);
        return ResponseEntity.ok(inventory);
    }
}
