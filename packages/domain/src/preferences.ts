export type AppLanguage = "vi" | "en";
export type AppThemeMode = "light" | "dark" | "system";

export type RiderPreferences = {
  language: AppLanguage;
  theme: AppThemeMode;
  keepScreenAwakeDuringNavigation: boolean;
  enableHaptics: boolean;
  enablePushNotifications: boolean;
};

export type AdminUser = {
  id: string;
  email: string;
  fullName: string;
  role: "super_admin" | "operator";
};

