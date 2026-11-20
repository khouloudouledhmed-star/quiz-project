
package tn.quiz.soap;

import jakarta.xml.ws.Endpoint;
import java.net.*;
import java.util.*;

public class Publisher {

    public static void main(String[] args) throws Exception {

        // Lancement du serveur SOAP
        Endpoint.publish(
                "http://0.0.0.0:8081/ws/score",
                new CalculScoreService()
        );

        System.out.println("SOAP Server started!");

        // Recherche automatique de l'adresse IPv4 du Wi-Fi
        Enumeration<NetworkInterface> interfaces =
                NetworkInterface.getNetworkInterfaces();

        boolean found = false;

        while (interfaces.hasMoreElements()) {
            NetworkInterface network = interfaces.nextElement();

            if (!network.isUp() || network.isLoopback()) {
                continue;
            }

            String name = network.getName().toLowerCase();
            String displayName = network.getDisplayName().toLowerCase();

            boolean isWifi =
                    name.contains("wi-fi") ||
                            name.contains("wifi") ||
                            name.contains("wlan") ||
                            displayName.contains("wi-fi") ||
                            displayName.contains("wifi") ||
                            displayName.contains("wireless");

            if (isWifi) {
                Enumeration<InetAddress> addresses =
                        network.getInetAddresses();

                while (addresses.hasMoreElements()) {
                    InetAddress address = addresses.nextElement();

                    if (address instanceof Inet4Address
                            && address.isSiteLocalAddress()) {

                        String ip = address.getHostAddress();

                        System.out.println("Wi-Fi IPv4: " + ip);
                        System.out.println(
                                "WSDL: http://" + ip +
                                        ":8081/ws/score?wsdl"
                        );

                        found = true;
                    }
                }
            }
        }

        if (!found) {
            System.out.println(
                    "Wi-Fi IPv4 not found. Check your network connection."
            );
        }
    }
}
