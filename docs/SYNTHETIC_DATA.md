# Training data and PillForge

Not everything we trained on is a photograph.

## The problem

AI Hub photographs **one physical pill per drug**. A model can learn that pill's scratches and speckles instead of learning to read its letters.

## PillForge

PillForge is our own synthetic pill renderer, written for this project with Python, OpenCV, NumPy and Pillow. It draws the same letters on thousands of different pills, so the letters are the only thing that stays the same.

![PillForge sample renders](images/pillforge_samples.jpg)

*Sample renders. They are training material, and some still look artificial.*

### How one image is made

1. **Pick what to write:** a real imprint, an invented string, a score line, a logo or nothing. The description (letters, shape, colour, size) comes from AI Hub label files and the MFDS (식약처) pill identification list.
2. **Cut the shape**, using real proportions where the size is known.
3. **Build a 3D surface:** a domed face with a bevelled edge.
4. **Press the letters in** as depth. Some are raised; capsules get printed ink.
5. **Colour and light it:** speckle, two-tone halves, gloss, scratches, a lamp from a random direction.
6. **Place it** on a random background with a shadow.
7. **Photograph it badly:** tilt, rotation, blur, glare, noise, low resolution, JPEG.

Because we choose the letters before drawing, every label is correct. Imprints held out for testing are never rendered.

## What we trained on

| When (2026) | Data | Outcome |
|---|---|---|
| Early Sep | First reader: about 16,000 renders and 4,000 real crops (30 drugs) | Replaced |
| 29 Sep | AI Hub crops, 41,314 official MFDS pill faces, 56,000 renders | Readers went live |
| End of Sep | 40,000 more renders with lowercase imprints, plus phone effects | Second round of reader training |
| Mid Oct | About 235,000 renders including Korean text | The main retrain did not pass our tests |

**29 Sep result, on drugs held out from training (exact reading):**

| Reader | Before | After |
|---|---|---|
| Imprint reader | 34% | 72% |
| OCR (attention) | 47% | 79% |
| OCR (CTC) | 37% | 81% |

That gain comes from all three data sources together.

## Other things we tried

| Method | Outcome |
|---|---|
| Phone effects and background swaps on studio photos | Phone effects used in the second round |
| Phone-like crops made from official MFDS photos | Made for the mid-October retrain |
| Multi-pill practice scenes for the detector | Detector retrain rejected |
| Photoreal soft gels in Blender | No gain, not shipped |

We also photographed 18 over-the-counter pills ourselves, for an extra vote from real photos and a separate exam set.
