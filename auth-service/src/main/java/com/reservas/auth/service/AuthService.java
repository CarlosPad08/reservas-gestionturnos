package com.reservas.auth.service;

import com.reservas.auth.dto.LoginRequest;
import com.reservas.auth.dto.LoginResponse;
import com.reservas.auth.dto.RegisterRequest;
import com.reservas.auth.dto.UsuarioDTO;
import com.reservas.auth.model.Usuario;
import com.reservas.auth.repository.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {
    
    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    
    @Value("${jwt.expiration}")
    private Long jwtExpiration;
    
    public UsuarioDTO register(RegisterRequest request) {
        // Validar que no exista el username
        if (usuarioRepository.existsByUsername(request.getUsername())) {
            throw new RuntimeException("El username ya existe");
        }
        
        // Validar que no exista el email
        if (usuarioRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("El email ya está registrado");
        }
        
        // Crear usuario
        Usuario usuario = new Usuario();
        usuario.setUsername(request.getUsername());
        usuario.setEmail(request.getEmail());
        usuario.setPassword(passwordEncoder.encode(request.getPassword()));
        // Si no se proporciona rol, usar CLIENTE por defecto
        usuario.setRol(request.getRol() != null ? request.getRol() : com.reservas.auth.model.Rol.CLIENTE);
        usuario.setActivo(true);
        
        // Guardar
        Usuario savedUsuario = usuarioRepository.save(usuario);
        
        // Convertir a DTO
        return convertToDTO(savedUsuario);
    }
    
    public LoginResponse login(LoginRequest request) {
        // Buscar usuario
        Usuario usuario = usuarioRepository.findByUsername(request.getUsername())
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        
        // Validar password
        if (!passwordEncoder.matches(request.getPassword(), usuario.getPassword())) {
            throw new RuntimeException("Contraseña incorrecta");
        }
        
        // Validar que esté activo
        if (!usuario.isActivo()) {
            throw new RuntimeException("Usuario inactivo");
        }
        
        // Generar token
        String token = jwtService.generateToken(usuario.getUsername(), usuario.getRol().name());
        
        return new LoginResponse(token, "Bearer", jwtExpiration);
    }
    
    public boolean validateToken(String token) {
        try {
            String username = jwtService.extractUsername(token);
            return usuarioRepository.findByUsername(username).isPresent() 
                   && jwtService.validateToken(token, username);
        } catch (Exception e) {
            return false;
        }
    }
    
    public UsuarioDTO getUsuarioByUsername(String username) {
        Usuario usuario = usuarioRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("Usuario no encontrado"));
        return convertToDTO(usuario);
    }
    
    private UsuarioDTO convertToDTO(Usuario usuario) {
        UsuarioDTO dto = new UsuarioDTO();
        dto.setId(usuario.getId());
        dto.setUsername(usuario.getUsername());
        dto.setEmail(usuario.getEmail());
        dto.setRol(usuario.getRol());
        dto.setCreatedAt(usuario.getCreatedAt());
        dto.setActivo(usuario.isActivo());
        return dto;
    }
}
