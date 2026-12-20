using SkiaSharp;
using System;
using System.Globalization;
using System.Xml.Linq;

namespace AsBuiltReportDiagram
{
    internal class ImageProcessor
    {
        internal static int GetImageWidthFromFile(string imagePath)
        {
            try
            {
                using var image = SKBitmap.Decode(imagePath);
                return image?.Width ?? -1;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image from file: {ex.Message}");
                return -1; // Or throw a more specific exception
            }
        }
        internal static int GetImageHeightFromFile(string imagePath)
        {
            try
            {
                using var image = SKBitmap.Decode(imagePath);
                return image?.Height ?? -1;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image from file: {ex.Message}");
                return -1; // Or throw a more specific exception
            }
        }

        internal static SKBitmap? GetImagePropertiesFromFile(string imagePath)
        {
            try
            {
                return SKBitmap.Decode(imagePath);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image: {ex.Message}");
                return null; // Or throw a more specific exception
            }
        }
        internal static int GetImageWidthFromBase64(string base64String)
        {
            try
            {
                using var image = SKBitmap.Decode(Convert.FromBase64String(base64String));
                return image?.Width ?? -1;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image from Base64: {ex.Message}");
                return -1; // Or throw a more specific exception
            }
        }
        internal static int GetImageHeightFromBase64(string base64String)
        {
            try
            {
                using var image = SKBitmap.Decode(Convert.FromBase64String(base64String));
                return image?.Height ?? -1;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image from Base64: {ex.Message}");
                return -1; // Or throw a more specific exception
            }
        }

        internal static bool RotateImageFromFile(string imagePath, string outputPath, int angle)
        {
            try
            {
                using var image = SKBitmap.Decode(imagePath);
                if (image == null)
                {
                    return false;
                }

                int normalizedAngle = ((angle % 360) + 360) % 360;
                bool swapDimensions = normalizedAngle == 90 || normalizedAngle == 270;
                int outputWidth = swapDimensions ? image.Height : image.Width;
                int outputHeight = swapDimensions ? image.Width : image.Height;
                using var rotated = new SKBitmap(outputWidth, outputHeight, image.ColorType, image.AlphaType);
                rotated.Erase(SKColors.Transparent);
                using var canvas = new SKCanvas(rotated);
                canvas.Translate(outputWidth / 2f, outputHeight / 2f);
                canvas.RotateDegrees(angle);
                canvas.Translate(-image.Width / 2f, -image.Height / 2f);
                var sampling = new SKSamplingOptions(SKFilterMode.Linear, SKMipmapMode.Linear);
                canvas.DrawBitmap(image, 0, 0, sampling, null);
                return SaveBitmap(rotated, outputPath);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image from file: {ex.Message}");
                return false; // Or throw a more specific exception
            }
        }

        internal static bool ResizeImageFromFile(string imagePath, int newWidth, int newHeight, string outputPath)
        {
            try
            {
                using var image = SKBitmap.Decode(imagePath);
                if (image == null)
                {
                    return false;
                }

                var sampling = new SKSamplingOptions(SKFilterMode.Linear, SKMipmapMode.Linear);
                using var resized = image.Resize(new SKImageInfo(newWidth, newHeight, image.ColorType, image.AlphaType), sampling);
                if (resized == null)
                {
                    return false;
                }
                return SaveBitmap(resized, outputPath);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error loading image from file: {ex.Message}");
                return false; // Or throw a more specific exception
            }
        }

        internal static bool AddWatermarkToImage(string imagePath, string watermarkText, string outputPath, int fontSize, System.Drawing.Color fontColor, string fontName = "Arial", float opacity = 0.7f, string fontPath = "")
        {
            try
            {
                using var image = SKBitmap.Decode(imagePath);
                if (image == null)
                {
                    return false;
                }

                SKTypeface? typeface;
                if (!string.IsNullOrEmpty(fontPath) && File.Exists(fontPath))
                {
                    typeface = SKTypeface.FromFile(fontPath);
                }
                else
                {
                    typeface = SKTypeface.FromFamilyName(fontName);
                }
                typeface ??= SKTypeface.FromFamilyName("Arial");
                typeface ??= SKTypeface.Default;

                if (fontSize == 0)
                {
                    fontSize = Math.Max(1, ((image.Width + image.Height) / 2) / Math.Max(1, watermarkText.Length));
                }

                using var font = new SKFont(typeface, fontSize);

                // Set default font color to red if not provided
                if (fontColor == System.Drawing.Color.Empty)
                {
                    fontColor = System.Drawing.Color.Red;
                }



                // Parse font color
                float normalizedOpacity = NormalizeOpacity(opacity);
                byte alpha = (byte)Math.Round(255f * normalizedOpacity, MidpointRounding.AwayFromZero);
                var colorWithOpacity = new SKColor(fontColor.R, fontColor.G, fontColor.B, alpha);


                // Calculate center position
                using var paint = new SKPaint
                {
                    Color = colorWithOpacity,
                    IsAntialias = true
                };
                var textBounds = new SKRect();
                font.MeasureText(watermarkText, out textBounds);
                float x = (image.Width - textBounds.Width) / 2f - textBounds.Left;
                float y = (image.Height - textBounds.Height) / 2f - textBounds.Top;
                float centerX = image.Width / 2f;
                float centerY = image.Height / 2f;

                using var canvas = new SKCanvas(image);
                canvas.Save();
                canvas.Translate(centerX, centerY);
                canvas.RotateDegrees(-45);
                canvas.Translate(-centerX, -centerY);
                canvas.DrawText(watermarkText, x, y - textBounds.Top, SKTextAlign.Left, font, paint);
                canvas.Restore();

                return SaveBitmap(image, outputPath);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error adding watermark to image: {ex.Message}");
                return false;
            }
        }

        internal static bool AddWatermarkToSvg(string svgPath, string watermarkText, string outputPath, int fontSize, System.Drawing.Color fontColor, string fontName = "Arial", float opacity = 0.3f, int angle = -45)
        {
            try
            {
                XDocument document = XDocument.Load(svgPath);
                XElement? root = document.Root;
                if (root == null)
                {
                    throw new InvalidOperationException("Invalid SVG: root element not found.");
                }

                XNamespace ns = root.Name.Namespace;
                (float width, float height) = GetSvgSize(root);

                if (fontSize <= 0)
                {
                    int textLength = Math.Max(1, watermarkText.Length);
                    fontSize = (int)(((width + height) / 2f) / textLength);
                    fontSize = Math.Max(12, fontSize);
                }

                if (fontColor == System.Drawing.Color.Empty)
                {
                    fontColor = System.Drawing.Color.Red;
                }

                float normalizedOpacity = NormalizeOpacity(opacity);
                float centerX = width / 2f;
                float centerY = height / 2f;
                string fillColor = $"rgb({fontColor.R},{fontColor.G},{fontColor.B})";

                XElement watermarkGroup = new(
                    ns + "g",
                    new XAttribute("transform", $"translate({centerX.ToString(CultureInfo.InvariantCulture)} {centerY.ToString(CultureInfo.InvariantCulture)}) rotate({angle})"),
                    new XAttribute("pointer-events", "none"),
                    new XElement(
                        ns + "text",
                        new XAttribute("x", "0"),
                        new XAttribute("y", "0"),
                        new XAttribute("text-anchor", "middle"),
                        new XAttribute("dominant-baseline", "middle"),
                        new XAttribute("font-family", fontName),
                        new XAttribute("font-size", fontSize.ToString(CultureInfo.InvariantCulture)),
                        new XAttribute("font-style", "italic"),
                        new XAttribute("fill", fillColor),
                        new XAttribute("fill-opacity", normalizedOpacity.ToString("0.###", CultureInfo.InvariantCulture)),
                        watermarkText
                    )
                );

                root.Add(watermarkGroup);
                document.Save(outputPath);
                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error adding watermark to SVG: {ex.Message}");
                return false;
            }
        }

        private static (float Width, float Height) GetSvgSize(XElement root)
        {
            XAttribute? viewBoxAttribute = root.Attribute("viewBox");
            if (viewBoxAttribute != null)
            {
                string[] parts = viewBoxAttribute.Value
                    .Split(new[] { ' ', ',' }, StringSplitOptions.RemoveEmptyEntries);

                if (parts.Length == 4
                    && float.TryParse(parts[2], NumberStyles.Float, CultureInfo.InvariantCulture, out float vbWidth)
                    && float.TryParse(parts[3], NumberStyles.Float, CultureInfo.InvariantCulture, out float vbHeight)
                    && vbWidth > 0
                    && vbHeight > 0)
                {
                    return (vbWidth, vbHeight);
                }
            }

            float width = ParseSvgDimension(root.Attribute("width")?.Value);
            float height = ParseSvgDimension(root.Attribute("height")?.Value);

            if (width <= 0 || height <= 0)
            {
                return (1000f, 1000f);
            }

            return (width, height);
        }

        private static float ParseSvgDimension(string? dimension)
        {
            if (string.IsNullOrWhiteSpace(dimension))
            {
                return 0f;
            }

            string numeric = new string(dimension
                .TakeWhile(ch => char.IsDigit(ch) || ch == '.' || ch == '-')
                .ToArray());

            if (float.TryParse(numeric, NumberStyles.Float, CultureInfo.InvariantCulture, out float value))
            {
                return value;
            }

            return 0f;
        }

        internal static bool SetImageOpacity(string imagePath, int opacity, string outputPath)
        {
            try
            {
                float opacityValue = Math.Clamp(opacity / 100f, 0f, 1f);
                using var image = SKBitmap.Decode(imagePath);
                if (image == null)
                {
                    return false;
                }

                byte opacityByte = (byte)Math.Round(opacityValue * 255f, MidpointRounding.AwayFromZero);
                for (int y = 0; y < image.Height; y++)
                {
                    for (int x = 0; x < image.Width; x++)
                    {
                        SKColor color = image.GetPixel(x, y);
                        image.SetPixel(x, y, new SKColor(color.Red, color.Green, color.Blue, (byte)((color.Alpha * opacityByte) / 255)));
                    }
                }
                return SaveBitmap(image, outputPath);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Error setting image opacity: {ex.Message}");
                return false;
            }
        }

        private static float NormalizeOpacity(float opacity)
        {
            // Accept opacity inputs in either 0..1 or 0..100 range.
            float normalized = opacity > 1f ? opacity / 100f : opacity;
            return Math.Clamp(normalized, 0f, 1f);
        }

        private static bool SaveBitmap(SKBitmap bitmap, string outputPath)
        {
            string extension = Path.GetExtension(outputPath).ToLowerInvariant();
            SKEncodedImageFormat format = extension switch
            {
                ".jpg" or ".jpeg" => SKEncodedImageFormat.Jpeg,
                ".png" => SKEncodedImageFormat.Png,
                ".bmp" => SKEncodedImageFormat.Bmp,
                ".gif" => SKEncodedImageFormat.Gif,
                ".webp" => SKEncodedImageFormat.Webp,
                _ => SKEncodedImageFormat.Png
            };

            using var image = SKImage.FromBitmap(bitmap);
            using var data = image.Encode(format, 100);
            using var stream = File.Open(outputPath, FileMode.Create, FileAccess.Write);
            data.SaveTo(stream);
            return true;
        }
    }
}