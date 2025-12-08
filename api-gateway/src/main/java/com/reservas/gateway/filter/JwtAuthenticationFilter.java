package com.reservas.gateway.filter;

import com.reservas.gateway.config.JwtProperties;
import com.reservas.gateway.security.JwtUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.util.AntPathMatcher;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.util.List;

@Component
@Slf4j
public class JwtAuthenticationFilter implements GlobalFilter, Ordered {

    private final JwtUtil jwtUtil;
    private final JwtProperties jwtProperties;
    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    public JwtAuthenticationFilter(JwtUtil jwtUtil, JwtProperties jwtProperties) {
        this.jwtUtil = jwtUtil;
        this.jwtProperties = jwtProperties;
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();
        String path = request.getURI().getPath();

        log.debug("Procesando request: {} {}", request.getMethod(), path);

        // Verificar si es una ruta pública
        if (isPublicPath(path)) {
            log.debug("Ruta pública, permitiendo acceso: {}", path);
            return chain.filter(exchange);
        }

        // Obtener el token del header
        String authHeader = request.getHeaders().getFirst(jwtProperties.getHeader());

        if (authHeader == null || !authHeader.startsWith(jwtProperties.getPrefix())) {
            log.warn("Token no encontrado o formato inválido para: {}", path);
            return onError(exchange, "Token no proporcionado", HttpStatus.UNAUTHORIZED);
        }

        String token = authHeader.substring(jwtProperties.getPrefix().length());

        try {
            // Validar el token
            if (!jwtUtil.validateToken(token)) {
                log.warn("Token inválido o expirado");
                return onError(exchange, "Token inválido o expirado", HttpStatus.UNAUTHORIZED);
            }

            // Extraer información del usuario
            String username = jwtUtil.getUsername(token);
            List<String> roles = jwtUtil.getRoles(token);

            log.info("Usuario autenticado: {} con roles: {}", username, roles);

            // Verificar autorización por ruta
            if (!hasRequiredRole(path, roles)) {
                log.warn("Usuario {} no tiene permisos para acceder a: {}", username, path);
                return onError(exchange, "No tienes permisos para acceder a este recurso", HttpStatus.FORBIDDEN);
            }

            // Agregar información del usuario a los headers para los microservicios
            ServerHttpRequest modifiedRequest = request.mutate()
                    .header("X-User-Username", username)
                    .header("X-User-Roles", String.join(",", roles))
                    .build();

            log.debug("Request autorizado para usuario: {}", username);
            return chain.filter(exchange.mutate().request(modifiedRequest).build());

        } catch (Exception e) {
            log.error("Error procesando token: {}", e.getMessage());
            return onError(exchange, "Error al procesar token", HttpStatus.UNAUTHORIZED);
        }
    }

    private boolean isPublicPath(String path) {
        return jwtProperties.getPublicPaths().stream()
                .anyMatch(pattern -> pathMatcher.match(pattern, path));
    }

    private boolean hasRequiredRole(String path, List<String> userRoles) {
        // Rutas de administración (solo ADMIN)
        if (path.matches("/api/.*/(estadisticas|admin).*")) {
            return userRoles.contains("ADMIN");
        }

        // Rutas de empleados (ADMIN o EMPLEADO)
        if (path.matches("/api/agenda/.*") || path.matches("/api/pagos/.*")) {
            return userRoles.stream().anyMatch(role -> 
                role.equals("ADMIN") || role.equals("EMPLEADO")
            );
        }

        // Rutas de cliente (cualquier usuario autenticado)
        return !userRoles.isEmpty();
    }

    private Mono<Void> onError(ServerWebExchange exchange, String error, HttpStatus httpStatus) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(httpStatus);
        response.getHeaders().add("Content-Type", "application/json");
        String errorMessage = String.format("{\"error\": \"%s\", \"status\": %d}", error, httpStatus.value());
        return response.writeWith(Mono.just(response.bufferFactory().wrap(errorMessage.getBytes())));
    }

    @Override
    public int getOrder() {
        return -100; // Alta prioridad
    }
}
