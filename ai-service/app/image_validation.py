from dataclasses import dataclass, field
from io import BytesIO
from struct import error as StructError

from PIL import Image, UnidentifiedImageError

from .errors import ApiError

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
JPEG_SIGNATURE = b"\xff\xd8\xff"


@dataclass(frozen=True)
class ValidatedImage:
    content: bytes = field(repr=False)
    media_type: str


def unreadable_image() -> ApiError:
    return ApiError(422, "IMAGE_UNREADABLE", "The image could not be decoded.")


def pixel_limit_error() -> ApiError:
    return ApiError(413, "IMAGE_TOO_LARGE", "The image exceeds the pixel limit.")


def validate_image(content: bytes, max_pixels: int) -> ValidatedImage:
    if not content:
        raise unreadable_image()

    if content.startswith(PNG_SIGNATURE):
        image_format, media_type = "PNG", "image/png"
    elif content.startswith(JPEG_SIGNATURE):
        image_format, media_type = "JPEG", "image/jpeg"
    else:
        raise ApiError(415, "UNSUPPORTED_IMAGE_TYPE", "Only JPEG and PNG images are supported.")

    try:
        with Image.open(BytesIO(content), formats=(image_format,)) as image:
            if image.width * image.height > max_pixels:
                raise pixel_limit_error()
            if getattr(image, "n_frames", 1) != 1:
                raise ApiError(415, "UNSUPPORTED_IMAGE_TYPE", "Only single-frame images are supported.")
            image.verify()
        with Image.open(BytesIO(content), formats=(image_format,)) as image:
            image.load()
    except (Image.DecompressionBombError, Image.DecompressionBombWarning):
        raise pixel_limit_error() from None
    except (UnidentifiedImageError, OSError, SyntaxError, ValueError, StructError, EOFError):
        raise unreadable_image() from None

    return ValidatedImage(content=content, media_type=media_type)
