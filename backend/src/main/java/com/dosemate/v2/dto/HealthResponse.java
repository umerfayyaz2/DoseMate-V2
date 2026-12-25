package com.dosemate.v2.dto;

/**
 * DTO for the health-check endpoint.
 *
 * @param status      Current status of the backend ("UP")
 * @param application Application name identifier ("DoseMate V2")
 */
public record HealthResponse(String status, String application) {
}
