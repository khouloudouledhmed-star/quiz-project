package tn.quiz.api;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tn.quiz.api.Dto.AuthRequest;
import tn.quiz.api.Dto.AuthResponse;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private final UserRepository users;
    private final PasswordEncoder encoder;
    private final JwtService jwt;

    public AuthController(UserRepository users, PasswordEncoder encoder, JwtService jwt) {
        this.users = users;
        this.encoder = encoder;
        this.jwt = jwt;
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody AuthRequest r) {
        if (users.existsByEmail(r.email())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email déjà utilisé");
        }
        User u = new User();
        u.email = r.email();
        u.passwordHash = encoder.encode(r.password());
        users.save(u);
        return ResponseEntity.status(HttpStatus.CREATED).body(new AuthResponse(jwt.generate(u.email), u.email));
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody AuthRequest r) {
        User u = users.findByEmail(r.email()).orElseThrow(() ->
                new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect"));
        if (!encoder.matches(r.password(), u.passwordHash)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect");
        }
        return new AuthResponse(jwt.generate(u.email), u.email);
    }
}