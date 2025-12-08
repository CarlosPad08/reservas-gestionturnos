package com.reservas.gateway.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@ConfigurationProperties(prefix = "jwt")
@Data
public class JwtProperties {
    private String secret = "5367566B59703373367639792F423F4528482B4D6251655468576D5A71347437";
    private long expiration = 86400000; // 24 horas
    private String header = "Authorization";
    private String prefix = "Bearer ";
    
    // Rutas públicas que no requieren autenticación
    private List<String> publicPaths = List.of(
            "/api/auth/login",
            "/api/auth/register",
            "/actuator/**",
            "/fallback/**"
    );
}
