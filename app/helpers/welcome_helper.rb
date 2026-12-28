module WelcomeHelper
  # The welcome page shows a random one of these on each visit.
  # Free to use under the Unsplash License: https://unsplash.com/license
  # focus: the part of the photo that stays in view when it is cropped.
  # tone: whether the top left corner is light or dark. It decides if the logo on top of it is
  # the light theme version or the dark theme version.
  WELCOME_PHOTOS = [
    { file: "eyes-closed.webp", focus: "50% 42%", tone: "light",
      alt: "Woman with her eyes closed, holding white headphones to her ears",
      by: "Jair Medina Nossa", url: "https://unsplash.com/photos/woman-wearing-white-headphones--7Kkov230I0" },
    { file: "red-sweater.webp", focus: "50% 12%", tone: "dark",
      alt: "Woman in a red sweater with headphones around her neck, against an amber wall",
      by: "Olena Bohovyk", url: "https://unsplash.com/photos/woman-wearing-red-crew-neck-sweatshirt-2ZOHXRaZfFQ" },
    { file: "in-the-sun.webp", focus: "50% 32%", tone: "light",
      alt: "Smiling woman in sunglasses and headphones, looking at her phone in the sun",
      by: "Mariano Nocetti", url: "https://unsplash.com/photos/woman-standing-and-smiling-while-using-phone-eBoEQl7X1Hw" },
    { file: "mannequin.webp", focus: "50% 20%", tone: "light",
      alt: "Glossy orange mannequin head wearing white headphones",
      by: "engin akyurt", url: "https://unsplash.com/photos/headphones-on-glossy-orange-mannequin-5YufH0Cb0iU" }
  ].freeze

  def welcome_photos = WELCOME_PHOTOS
end
