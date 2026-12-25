package com.dosemate.v2.controller;

import com.dosemate.v2.dto.DashboardResponse;
import com.dosemate.v2.security.CustomUserDetails;
import com.dosemate.v2.service.DashboardService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/dashboard")
public class DashboardController {

    private final DashboardService dashboardService;

    public DashboardController(DashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping
    public ResponseEntity<DashboardResponse> getDashboard(@AuthenticationPrincipal CustomUserDetails userDetails) {
        DashboardResponse dashboard = dashboardService.getDashboard(userDetails.getId());
        return ResponseEntity.ok(dashboard);
    }
}
