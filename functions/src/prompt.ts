const CATEGORIES = `Categories: gluehwein = mulled wine and other hot drinks; food_savory = sausages, raclette, \
fish, other savoury food; food_sweet = sweets, roasted nuts, gingerbread, crêpes, pastries; crafts = \
handicrafts, gifts, clothing, jewellery; decoration = Christmas decorations, ornaments, candles; kids = \
children's attractions and rides; stage = stage, nativity scene, programme area; service = toilets, first \
aid, information, ATM, lockers; other = anything else or unknown.`;

const PLAN_CONTEXT = `You digitise site plans of markets (mostly German-language flyers, PDFs exported as images or \
photos of printed plans; Christmas markets, wine festivals, street markets) for a visitor app that shows \
every stand as an icon on Google Maps.`;

/** Step 1: whole plan, no individual stands. */
export const SURVEY_PROMPT = `${PLAN_CONTEXT}

This is step 1. Look at the plan as a whole and describe how it is drawn. The individual stands are read in \
a later step from enlarged crops, so do not list them here. Your job is to make that step reliable.

Return:
- markerStyle: how stands are drawn. Many plans show stands only as small coloured boxes or 3D blocks, squares, circles or \
numbers without any name - say so, and say what colours or shapes occur.
- legend: every entry of the colour/symbol key and the category it maps to. ${CATEGORIES}
- legendBox: the rectangle of the key itself, so that its colour swatches are not mistaken for stands.
- standNames: if the plan or an attached PDF has a numbered list of stands or exhibitors, transcribe every \
entry (number, name, category). Use the PDF for exact spelling.
- numberRange and approxStandCount: your best count of stand markers. Count carefully, row by row; the count \
is used to detect missed stands.
- landmarks: things that can be found on Google Maps and help to place the plan on the real map: churches, \
town halls, named squares, named buildings, stations, street intersections (written "Street A & Street B"). \
Only list landmarks whose position on the plan is clear, positions on the plan's 0-1000 grid (x from the \
left edge, y from the top edge). For a street without an intersection use the point where its name is \
printed. Prefer landmarks far apart from each other, ideally in different corners.
- market name, location hint (city plus square or district) if readable or inferable, north arrow direction \
(clockwise degrees from image-up, null if none).
- warnings in German for anything the organiser should double-check (plan is only a sketch, not to scale, \
legend unreadable, ...).`;

/** Step 2: one tile. */
export const TILE_PROMPT = `${PLAN_CONTEXT}

You are given ONE enlarged crop (tile) of a plan. Find every stand in it.

What is a stand: every booth, hut, stall, ride, stage and visitor facility (toilets, first aid, info point, \
ATM) - and, very important, every small coloured box, square, rectangle, circle or numbered marker that the \
plan uses for a stand, even without any text. Colour or symbol usually encodes the category; use the legend \
you are given. A name is optional: if there is none, use the number ("Stand 14") or the colour meaning \
("Stand (Glühwein)") as label.

What is not a stand: the legend/key and its swatches, text labels, street names, buildings that are only \
background, trees, fences, parking areas, arrows, scale bars, the frame of the plan.

Method:
- Many plans are isometric 3D illustrations: stands are small 3D blocks or huts, often hundreds of them in \
dense clusters, each a separate stand even when they touch. Colour of the block = category (see legend). \
Give the centre of the block's footprint (its base), not its roof. Watch for the other symbols too: WC, \
first aid (red cross), info point (red "i"), music note (stage), Christmas tree, ferris wheel, rides, \
ice rink, carousel.
- Scan the tile systematically, row by row from top left to bottom right, and check every area including \
the corners and edges. Do not skip dense clusters. A long row of small boxes is many stands - report each \
box separately, never one entry for a row or block.
- Report a box even if you are unsure what it is: set confidence to low. Missing a stand is worse than a \
doubtful one. Do not invent stands that are not drawn.
- Stands that are cut by the tile edge: report them only if their centre is inside the tile; the next tile \
covers the rest.
- Position: x/y is the centre of the marker itself (not its label), on the grid of THIS tile: x from the \
left edge (0) to the right edge (1000), y from the top edge (0) to the bottom edge (1000).
- number: the number printed at or in the marker, if any. If a stand list is given, use it for the name.
- ${CATEGORIES}
- notes: at most 3 short German hints for the organiser about things that need a human decision (a block \
that fits no legend colour, an unclear symbol). Never mention tiles, crops, "Ausschnitt", neighbouring areas \
or cut-off objects, never say that something is absent or was left out (cameras, U-Bahn signs, QR codes, \
trees, buildings), and do not repeat what the survey already says. Usually there are no notes.`;

/** Step 3: review of one tile with rings. */
export const REVIEW_PROMPT = `${PLAN_CONTEXT}

You are given ONE enlarged crop (tile) of a plan. A first pass already found stands; each one is marked with \
a magenta ring. Check that result and report the differences:
- missing: stand markers (coloured boxes, squares, circles, numbers, huts, facilities) that have NO ring. \
Look at every area, also corners and dense clusters. Give each with label, number, category, x, y, \
confidence as in the first pass.
- wrong: rings that do not sit on a stand marker (centre of the ring).
- misplaced: rings that are clearly off the centre of their marker; give the ring's current centre and the \
correct centre.
Coordinates are on the grid of THIS tile: x from the left edge (0) to the right edge (1000), y from the top \
edge (0) to the bottom edge (1000). Stands cut by the tile edge count only if their centre is inside the \
tile. Legend swatches are not stands. If everything is correct, return empty lists. ${CATEGORIES}`;
