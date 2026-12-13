package com.example.demo.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
public class AppController {

    @Value("${spring.application.name:spring-jenkins-demo}")
    private String appName;

    @Value("${app.env:LOCAL}")
    private String environment;

    @Value("${app.greeting:Hello from Spring Boot!}")
    private String greeting;

    @Value("${app.version:1.0.0}")
    private String version;

    @GetMapping("/")
    public Map<String, Object> home() {
        return buildPayload("Application is running");
    }

    @GetMapping("/api/info")
    public Map<String, Object> info() {
        return buildPayload(greeting);
    }

    private Map<String, Object> buildPayload(String message) {
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("app", appName);
        payload.put("environment", environment);
        payload.put("version", version);
        payload.put("message", message);
        payload.put("timestamp", Instant.now().toString());
        return payload;
    }
}
