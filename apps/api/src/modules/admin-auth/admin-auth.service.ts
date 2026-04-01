import { Injectable, UnauthorizedException } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { JwtService } from "@nestjs/jwt";

@Injectable()
export class AdminAuthService {
  constructor(
    private readonly configService: ConfigService,
    private readonly jwtService: JwtService,
  ) {}

  login(email: string, password: string) {
    const expectedEmail = this.configService.get<string>(
      "ADMIN_EMAIL",
      "admin@vietmotor.local",
    );
    const expectedPassword = this.configService.get<string>(
      "ADMIN_PASSWORD",
      "vietmotor-admin",
    );

    if (email !== expectedEmail || password !== expectedPassword) {
      throw new UnauthorizedException("Invalid admin credentials.");
    }

    return {
      accessToken: this.jwtService.sign({
        sub: "admin-local",
        role: "super_admin",
        email,
      }),
      admin: {
        id: "admin-local",
        email,
        role: "super_admin",
      },
    };
  }
}

