
import java.net.*;
import java.io.*;

public class TCPClient {
    public static void main(String[] args) {
        try {
            Socket socket = new Socket("localhost", 5000);

            System.out.println("Connected to server!");

            BufferedReader in = new BufferedReader(
                new InputStreamReader(socket.getInputStream())
            );

            PrintWriter out = new PrintWriter(
                socket.getOutputStream(), true
            );

            out.println("Hello Server!");

            String response = in.readLine();

            System.out.println("Server Response: " + response);

            in.close();
            out.close();
            socket.close();

        } catch (Exception e) {
            System.out.println(e);
        }
    }
}