
import java.net.*;

public class UDPServer {
    public static void main(String[] args) {
        try {
            DatagramSocket serverSocket = new DatagramSocket(5000);

            System.out.println("UDP Server is waiting for client...");

            byte[] receiveData = new byte[1024];

            DatagramPacket receivePacket =
                new DatagramPacket(receiveData, receiveData.length);

            serverSocket.receive(receivePacket);

            String message = new String(
                receivePacket.getData(),
                0,
                receivePacket.getLength()
            );

            System.out.println("Message from client: " + message);

            String reply = "Hello Client! Message received.";

            byte[] sendData = reply.getBytes();

            InetAddress clientAddress = receivePacket.getAddress();
            int clientPort = receivePacket.getPort();

            DatagramPacket sendPacket = new DatagramPacket(
                sendData,
                sendData.length,
                clientAddress,
                clientPort
            );

            serverSocket.send(sendPacket);

            System.out.println("Reply sent to client.");

            serverSocket.close();

        } catch (Exception e) {
            System.out.println(e);
        }
    }
}