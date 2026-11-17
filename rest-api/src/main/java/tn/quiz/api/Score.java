package tn.quiz.api;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
public class Score {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;

    public String userEmail;
    public String categorie;
    public String difficulte;
    public int bonnesReponses;
    public int totalQuestions;
    public double score;
    public String mention;
    public LocalDateTime dateJeu;
}