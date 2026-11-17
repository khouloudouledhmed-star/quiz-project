package tn.quiz.soap;

import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;

@WebService(serviceName = "CalculScore")
public class CalculScoreService {

    @WebMethod
    public double calculerScore(
            @WebParam(name = "bonnesReponses") int bonnesReponses,
            @WebParam(name = "totalQuestions") int totalQuestions,
            @WebParam(name = "difficulte") String difficulte) {
        if (totalQuestions <= 0) return 0;
        double coef = switch (difficulte.toLowerCase()) {
            case "hard" -> 2.0;
            case "medium" -> 1.5;
            default -> 1.0;
        };
        double score = (bonnesReponses * 100.0 / totalQuestions) * coef;
        return Math.min(score, 100);
    }

    @WebMethod
    public String mention(@WebParam(name = "score") double score) {
        if (score >= 80) return "Excellent";
        if (score >= 50) return "Bien";
        return "À améliorer";
    }
}