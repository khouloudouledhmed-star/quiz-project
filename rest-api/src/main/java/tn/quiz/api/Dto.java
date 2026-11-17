package tn.quiz.api;

import jakarta.validation.constraints.*;

public class Dto {
    public record AuthRequest(
            @Email @NotBlank String email,
            @NotBlank @Size(min = 6) String password) {}

    public record AuthResponse(String token, String email) {}

    public record ScoreRequest(
            @NotBlank String categorie,
            @Pattern(regexp = "easy|medium|hard") String difficulte,
            @Min(0) int bonnesReponses,
            @Min(1) int totalQuestions,
            @DecimalMin("0") @DecimalMax("100") double score,
            @NotBlank String mention) {}

    public record ClassementItem(String utilisateur, double score, String mention, String difficulte) {}
}