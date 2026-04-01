import {
  OnGatewayConnection,
  OnGatewayDisconnect,
  WebSocketGateway,
  WebSocketServer,
} from "@nestjs/websockets";
import type { Server, Socket } from "socket.io";
import type {
  IncidentUpdatedEvent,
  NavigationAlertEvent,
  RouteReroutedEvent,
} from "@vietmotor/contracts";

@WebSocketGateway({
  cors: {
    origin: "*",
  },
  namespace: "/realtime",
})
export class RealtimeGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server!: Server;

  handleConnection(client: Socket) {
    client.emit("server.ready", {
      connectedAt: new Date().toISOString(),
    });
  }

  handleDisconnect() {
    return;
  }

  broadcastIncident(event: IncidentUpdatedEvent) {
    this.server.emit(event.event, event);
  }

  broadcastReroute(event: RouteReroutedEvent) {
    this.server.emit(event.event, event);
  }

  broadcastAlert(event: NavigationAlertEvent) {
    this.server.emit(event.event, event);
  }
}

