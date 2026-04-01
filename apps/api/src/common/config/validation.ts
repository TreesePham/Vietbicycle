import * as Joi from "joi";

export const envValidationSchema = Joi.object({
  APP_NAME: Joi.string().default("VietMotor"),
  API_PORT: Joi.number().default(4000),
  API_BASE_URL: Joi.string().uri().default("http://localhost:4000"),
  DATABASE_URL: Joi.string().required(),
  REDIS_URL: Joi.string().required(),
  TOMTOM_API_KEY: Joi.string().allow("").optional(),
  TOMTOM_BASE_URL: Joi.string().uri().default("https://api.tomtom.com"),
  JWT_ADMIN_SECRET: Joi.string().min(10).required(),
  ADMIN_EMAIL: Joi.string().email().default("admin@vietmotor.local"),
  ADMIN_PASSWORD: Joi.string().min(8).default("vietmotor-admin")
});

