package tn.quiz.api;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface ScoreRepository extends JpaRepository<Score, Long> {
    List<Score> findByUserEmailOrderByDateJeuDesc(String userEmail);
    List<Score> findTop10ByOrderByScoreDesc();
}