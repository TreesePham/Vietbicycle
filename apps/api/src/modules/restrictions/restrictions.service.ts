import { Injectable } from "@nestjs/common";

@Injectable()
export class RestrictionsService {
  list() {
    return {
      updatedAt: new Date().toISOString(),
      restrictions: [
        {
          id: "restriction-le-loi",
          type: "motorcycle_restriction",
          title: {
            vi: "Hạn chế xe máy trên đoạn Lê Lợi",
            en: "Motorcycle restriction on Le Loi segment",
          },
          active: true,
        },
      ],
    };
  }
}

