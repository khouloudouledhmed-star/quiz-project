package tn.quiz.api;

import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tn.quiz.api.Dto.ClassementItem;
import tn.quiz.api.Dto.ScoreRequest;

import java.time.LocalDateTime;
import java.util.List;

@RestController
public class ScoreController {
    private final ScoreRepository scores;

    public ScoreController(ScoreRepository scores) {
        this.scores = scores;
    }

    @GetMapping("/scores")
    @SecurityRequirement(name = "bearerAuth")
    public List<Score> mesScores(HttpServletRequest req) {
        return scores.findByUserEmailOrderByDateJeuDesc((String) req.getAttribute("email"));
    }

    @PostMapping("/scores")
    @SecurityRequirement(name = "bearerAuth")
    public ResponseEntity<Score> ajouter(@Valid @RequestBody ScoreRequest r, HttpServletRequest req) {
        if (r.bonnesReponses() > r.totalQuestions()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "bonnesReponses > totalQuestions");
        }
        Score s = new Score();
        s.userEmail = (String) req.getAttribute("email");
        s.categorie = r.categorie();
        s.difficulte = r.difficulte();
        s.bonnesReponses = r.bonnesReponses();
        s.totalQuestions = r.totalQuestions();
        s.score = r.score();
        s.mention = r.mention();
        s.dateJeu = LocalDateTime.now();
        return ResponseEntity.status(HttpStatus.CREATED).body(scores.save(s));
    }

    @DeleteMapping("/scores/{id}")
    @SecurityRequirement(name = "bearerAuth")
    public ResponseEntity<Void> supprimer(@PathVariable Long id, HttpServletRequest req) {
        String email = (String) req.getAttribute("email");
        Score s = scores.findById(id)
                .filter(x -> x.userEmail.equals(email))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Score introuvable"));
        scores.delete(s);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/classement")
    public List<ClassementItem> classement() {
        return scores.findTop10ByOrderByScoreDesc().stream()
                .map(s -> new ClassementItem(s.userEmail.split("@")[0], s.score, s.mention, s.difficulte))
                .toList();
    }
}