import { z } from "zod";

/**
 * Fixed stand categories. Keys are stable and shared with the Flutter app
 * (lib/features/market_builder/models/stand_categories.dart).
 */
export const STAND_CATEGORIES = [
  "gluehwein",
  "food_savory",
  "food_sweet",
  "crafts",
  "decoration",
  "kids",
  "stage",
  "service",
  "other",
] as const;

export const LANDMARK_KINDS = [
  "church",
  "town_hall",
  "square",
  "building",
  "station",
  "intersection",
  "street",
  "other",
] as const;

/** Coordinates are on a 0..1000 grid, origin top-left of the plan image. */
export const PlanAnalysisSchema = z.object({
  marketName: z.string().nullable(),
  locationHint: z
    .string()
    .nullable()
    .describe("City and square/area of the market as far as readable on the plan"),
  northArrowDegrees: z
    .number()
    .nullable()
    .describe(
      "Clockwise angle from image-up to the north arrow, null if the plan has no north arrow",
    ),
  stands: z.array(
    z.object({
      label: z.string().describe("Name of the stand as written, or a short description"),
      number: z.string().nullable().describe("Stand number from the plan/legend, if any"),
      category: z.enum(STAND_CATEGORIES),
      x: z.number(),
      y: z.number(),
      confidence: z.enum(["low", "medium", "high"]),
    }),
  ),
  landmarks: z.array(
    z.object({
      name: z
        .string()
        .describe(
          "Searchable name, e.g. 'Frauenkirche' or 'Kaufingerstraße & Augustinerstraße'",
        ),
      kind: z.enum(LANDMARK_KINDS),
      x: z.number(),
      y: z.number(),
    }),
  ),
  warnings: z.array(z.string()),
});

export type PlanAnalysis = z.infer<typeof PlanAnalysisSchema>;

const Grid = z.number().describe("Position on the 0..1000 grid");
const Confidence = z.enum(["low", "medium", "high"]);

/**
 * Step 1: the plan as a whole. Legend and drawing style are read once and then
 * handed to every tile, so all tiles read colours and symbols the same way.
 */
export const PlanSurveySchema = z.object({
  marketName: z.string().nullable(),
  locationHint: z.string().nullable(),
  northArrowDegrees: z.number().nullable(),
  markerStyle: z
    .string()
    .describe(
      "How stands are drawn, e.g. 'small coloured squares with a white number, colour = category' or 'brown hut symbols with names'. Mention size relative to the plan.",
    ),
  legend: z
    .array(
      z.object({
        marker: z.string().describe("Colour, symbol or number range as drawn, e.g. 'red square', 'blue circle', '1-12'"),
        meaning: z.string().describe("What the legend says it stands for, in the plan's wording"),
        category: z.enum(STAND_CATEGORIES),
      }),
    )
    .describe("Colour/symbol legend. Empty if the plan has none."),
  legendBox: z
    .object({ x0: Grid, y0: Grid, x1: Grid, y1: Grid })
    .nullable()
    .describe("Rectangle that contains the legend/key itself (not the stands), null if there is none"),
  standNames: z
    .array(z.object({ number: z.string(), name: z.string(), category: z.enum(STAND_CATEGORIES) }))
    .describe("Entries of a numbered list of stands/exhibitors on the plan, if present. Empty otherwise."),
  numberRange: z
    .object({ min: z.number(), max: z.number() })
    .nullable()
    .describe("Lowest and highest stand number if stands are numbered consecutively, else null"),
  approxStandCount: z
    .number()
    .nullable()
    .describe("Your best count of all stand markers on the plan (not legend swatches); null if you cannot tell"),
  landmarks: z.array(
    z.object({
      name: z.string(),
      kind: z.enum(LANDMARK_KINDS),
      x: Grid,
      y: Grid,
    }),
  ),
  warnings: z.array(z.string()),
});
export type PlanSurvey = z.infer<typeof PlanSurveySchema>;

/** Step 2: stands found in one tile, on the tile's own 0..1000 grid. */
export const TileStandsSchema = z.object({
  stands: z.array(
    z.object({
      label: z.string(),
      number: z.string().nullable(),
      category: z.enum(STAND_CATEGORIES),
      x: Grid,
      y: Grid,
      confidence: Confidence,
    }),
  ),
  notes: z.array(z.string()).describe("Things the organiser should double-check, in German"),
});
export type TileStands = z.infer<typeof TileStandsSchema>;

/** Step 3: review of one tile with rings drawn around the stands found so far. */
export const TileReviewSchema = z.object({
  missing: z.array(TileStandsSchema.shape.stands.element),
  wrong: z
    .array(z.object({ x: Grid, y: Grid }))
    .describe("Centre of rings that do not sit on a stand marker"),
  misplaced: z.array(z.object({ fromX: Grid, fromY: Grid, toX: Grid, toY: Grid })),
});
export type TileReview = z.infer<typeof TileReviewSchema>;
