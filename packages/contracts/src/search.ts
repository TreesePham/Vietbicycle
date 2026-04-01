import type { Coordinates } from "@vietmotor/domain";

export type SearchSuggestionDto = {
  id: string;
  title: string;
  subtitle?: string;
  coordinates: Coordinates;
  category?: string;
};

export type SearchResponseDto = {
  query: string;
  suggestions: SearchSuggestionDto[];
};

