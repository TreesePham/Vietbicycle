import { Controller, Get } from "@nestjs/common";
import { RestrictionsService } from "./restrictions.service";

@Controller("restrictions")
export class RestrictionsController {
  constructor(private readonly restrictionsService: RestrictionsService) {}

  @Get()
  list() {
    return this.restrictionsService.list();
  }
}

