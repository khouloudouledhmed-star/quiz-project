package tn.quiz.api;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.io.IOException;

@Component
public class JwtInterceptor implements HandlerInterceptor {
    private final JwtService jwt;

    public JwtInterceptor(JwtService jwt) {
        this.jwt = jwt;
    }

    @Override
    public boolean preHandle(HttpServletRequest req, HttpServletResponse res, Object handler) throws IOException {
        if ("OPTIONS".equals(req.getMethod())) return true;
        String header = req.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) {
            unauthorized(res);
            return false;
        }
        try {
            req.setAttribute("email", jwt.extractEmail(header.substring(7)));
            return true;
        } catch (Exception e) {
            unauthorized(res);
            return false;
        }
    }

    private void unauthorized(HttpServletResponse res) throws IOException {
        res.setStatus(401);
        res.setContentType("application/json");
        res.getWriter().write("{\"erreur\":\"Token manquant ou invalide\"}");
    }
}