import { Injectable } from "@nestjs/common";

@Injectable()
export class SettingsService {
  getPublicSettings() {
    return {
      appName: "VietMotor",
      supportedLanguages: ["vi", "en"],
      supportedThemes: ["light", "dark", "system"],
      defaultRegion: "Ho Chi Minh City",
      features: {
        voiceGuidance: false,
        pushNotifications: true,
        routePreview: true,
        backgroundNavigation: true,
      },
    };
  }
}

