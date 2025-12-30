package com.ecobank.core.controller;

import com.ecobank.core.entity.BulkImport;
import com.ecobank.core.entity.User;
import com.ecobank.core.service.BulkImportService;
import com.ecobank.core.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/bulk-import")
@CrossOrigin(origins = "*")
public class BulkImportController {

    @Autowired
    private BulkImportService bulkImportService;

    @Autowired
    private UserService userService;

    /**
     * Upload and process CSV file for bulk import
     */
    @PostMapping("/upload")
    public ResponseEntity<Map<String, Object>> uploadCsv(
            @RequestParam("file") MultipartFile file,
            @RequestParam("accountId") String accountId,
            Authentication authentication
    ) {
        Map<String, Object> response = new HashMap<>();

        try {
            // Validate file
            if (file.isEmpty()) {
                response.put("success", false);
                response.put("error", "File is empty");
                return ResponseEntity.badRequest().body(response);
            }

            // Validate file type
            String filename = file.getOriginalFilename();
            if (filename == null || !filename.toLowerCase().endsWith(".csv")) {
                response.put("success", false);
                response.put("error", "Only CSV files are supported");
                return ResponseEntity.badRequest().body(response);
            }

            // Get current user
            User currentUser = userService.findByEmail(authentication.getName())
                    .orElseThrow(() -> new RuntimeException("User not found"));

            // Process import
            BulkImport bulkImport = bulkImportService.processCsvImport(
                    currentUser.getId(),
                    UUID.fromString(accountId),
                    file
            );

            response.put("success", true);
            response.put("bulkImport", convertBulkImportToMap(bulkImport));

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            response.put("success", false);
            response.put("error", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
        }
    }

    /**
     * Get import details
     */
    @GetMapping("/{importId}")
    public ResponseEntity<Map<String, Object>> getImport(
            @PathVariable String importId,
            Authentication authentication
    ) {
        try {
            BulkImport bulkImport = bulkImportService.getImportById(UUID.fromString(importId));
            User currentUser = userService.findByEmail(authentication.getName())
                    .orElseThrow(() -> new RuntimeException("User not found"));

            // Verify ownership
            if (!bulkImport.getUser().getId().equals(currentUser.getId())) {
                return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
            }

            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("bulkImport", convertBulkImportToMap(bulkImport));

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("error", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
        }
    }

    /**
     * Convert BulkImport entity to Map for JSON response
     */
    private Map<String, Object> convertBulkImportToMap(BulkImport bulkImport) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", bulkImport.getId().toString());
        map.put("userId", bulkImport.getUser().getId().toString());
        map.put("accountId", bulkImport.getAccount() != null ?
                bulkImport.getAccount().getId().toString() : null);
        map.put("fileName", bulkImport.getFileName());
        map.put("fileFormat", bulkImport.getFileFormat());
        map.put("totalRows", bulkImport.getTotalRows());
        map.put("successfulRows", bulkImport.getSuccessfulRows());
        map.put("failedRows", bulkImport.getFailedRows());
        map.put("status", bulkImport.getStatus());
        map.put("errorLog", bulkImport.getErrorLog());
        map.put("importDetails", bulkImport.getImportDetails());
        map.put("createdAt", bulkImport.getCreatedAt());
        map.put("completedAt", bulkImport.getCompletedAt());
        return map;
    }
}
