package tn.quiz.soap;

import jakarta.xml.ws.Endpoint;

public class Publisher {
    public static void main(String[] args) {
        Endpoint.publish("http://localhost:8081/ws/score", new CalculScoreService());
        System.out.println("WSDL: http://localhost:8081/ws/score?wsdl");
    }
}