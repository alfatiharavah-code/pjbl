<?php

namespace App\Helpers;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ImageHelper
{
    /**
     * Upload and compress image file
     *
     * @param UploadedFile $file
     * @param string $directory Directory in storage/app/public (e.g., 'avatars', 'competitions')
     * @param int $maxWidth Maximum width in pixels
     * @param int $quality JPEG quality (0-100)
     * @return string Root-relative URL (/storage/...), resolved against the API host by clients
     */
    public static function uploadAndCompress(
        UploadedFile $file,
        string $directory,
        int $maxWidth = 1200,
        int $quality = 80
    ): string {
        // Generate unique filename
        $filename = Str::uuid() . '.jpg';
        $path = $directory . '/' . $filename;
        
        // Get image info
        $imageInfo = getimagesize($file->getRealPath());
        if (!$imageInfo) {
            throw new \Exception('Invalid image file');
        }

        $mimeType = $imageInfo['mime'];
        
        // Create image resource from uploaded file
        $sourceImage = match ($mimeType) {
            'image/jpeg' => imagecreatefromjpeg($file->getRealPath()),
            'image/png' => imagecreatefrompng($file->getRealPath()),
            'image/gif' => imagecreatefromgif($file->getRealPath()),
            'image/webp' => imagecreatefromwebp($file->getRealPath()),
            default => throw new \Exception('Unsupported image type: ' . $mimeType),
        };

        if (!$sourceImage) {
            throw new \Exception('Failed to create image resource');
        }

        // Get original dimensions
        $originalWidth = imagesx($sourceImage);
        $originalHeight = imagesy($sourceImage);

        // Calculate new dimensions
        if ($originalWidth > $maxWidth) {
            $newWidth = $maxWidth;
            $newHeight = (int) ($originalHeight * ($maxWidth / $originalWidth));
        } else {
            $newWidth = $originalWidth;
            $newHeight = $originalHeight;
        }

        // Create new image with calculated dimensions
        $newImage = imagecreatetruecolor($newWidth, $newHeight);
        
        // Preserve transparency for PNG
        if ($mimeType === 'image/png') {
            imagealphablending($newImage, false);
            imagesavealpha($newImage, true);
            $transparent = imagecolorallocatealpha($newImage, 255, 255, 255, 127);
            imagefilledrectangle($newImage, 0, 0, $newWidth, $newHeight, $transparent);
        }

        // Resize image
        imagecopyresampled(
            $newImage,
            $sourceImage,
            0, 0, 0, 0,
            $newWidth,
            $newHeight,
            $originalWidth,
            $originalHeight
        );

        // Save to temporary file
        $tempPath = sys_get_temp_dir() . '/' . $filename;
        imagejpeg($newImage, $tempPath, $quality);

        // Free memory
        imagedestroy($sourceImage);
        imagedestroy($newImage);

        // Upload to storage
        Storage::disk('public')->put($path, file_get_contents($tempPath));

        // Delete temporary file
        @unlink($tempPath);

        // Return public URL
        return '/storage/' . $path;
    }

    /**
     * Delete image from storage
     *
     * @param string $url Public URL of the image
     * @return bool
     */
    public static function delete(?string $url): bool
    {
        if (!$url) {
            return false;
        }

        // Extract path from URL
        // URL format: /storage/avatars/uuid.jpg
        $marker = '/storage/';
        $pos = strpos($url, $marker);
        if ($pos === false) {
            return false; // external URL, nothing stored locally
        }

        return Storage::disk('public')->delete(substr($url, $pos + strlen($marker)));
    }

    /**
     * Upload avatar with square crop
     *
     * @param UploadedFile $file
     * @param int $size Square size in pixels
     * @param int $quality JPEG quality
     * @return string Public URL
     */
    public static function uploadAvatar(
        UploadedFile $file,
        int $size = 400,
        int $quality = 85
    ): string {
        $filename = Str::uuid() . '.jpg';
        $path = 'avatars/' . $filename;
        
        $imageInfo = getimagesize($file->getRealPath());
        if (!$imageInfo) {
            throw new \Exception('Invalid image file');
        }

        $mimeType = $imageInfo['mime'];
        
        $sourceImage = match ($mimeType) {
            'image/jpeg' => imagecreatefromjpeg($file->getRealPath()),
            'image/png' => imagecreatefrompng($file->getRealPath()),
            'image/gif' => imagecreatefromgif($file->getRealPath()),
            'image/webp' => imagecreatefromwebp($file->getRealPath()),
            default => throw new \Exception('Unsupported image type'),
        };

        if (!$sourceImage) {
            throw new \Exception('Failed to create image resource');
        }

        $originalWidth = imagesx($sourceImage);
        $originalHeight = imagesy($sourceImage);

        // Calculate crop dimensions (center crop to square)
        $cropSize = min($originalWidth, $originalHeight);
        $cropX = (int) (($originalWidth - $cropSize) / 2);
        $cropY = (int) (($originalHeight - $cropSize) / 2);

        // Create square image
        $newImage = imagecreatetruecolor($size, $size);
        
        // Resize and crop to square
        imagecopyresampled(
            $newImage,
            $sourceImage,
            0, 0,
            $cropX, $cropY,
            $size, $size,
            $cropSize, $cropSize
        );

        // Save to temporary file
        $tempPath = sys_get_temp_dir() . '/' . $filename;
        imagejpeg($newImage, $tempPath, $quality);

        // Free memory
        imagedestroy($sourceImage);
        imagedestroy($newImage);

        // Upload to storage
        Storage::disk('public')->put($path, file_get_contents($tempPath));

        @unlink($tempPath);

        return '/storage/' . $path;
    }

    /**
     * Validate image file
     *
     * @param UploadedFile $file
     * @param int $maxSizeKB Max file size in KB
     * @return bool
     * @throws \Exception
     */
    public static function validate(UploadedFile $file, int $maxSizeKB = 5120): bool
    {
        // Check file size
        if ($file->getSize() > $maxSizeKB * 1024) {
            throw new \Exception('Image file size exceeds ' . $maxSizeKB . 'KB limit');
        }

        // Check if it's an image
        $allowedMimes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
        if (!in_array($file->getMimeType(), $allowedMimes)) {
            throw new \Exception('File must be an image (JPEG, PNG, GIF, or WebP)');
        }

        // Verify it's a valid image
        $imageInfo = getimagesize($file->getRealPath());
        if (!$imageInfo) {
            throw new \Exception('Invalid or corrupted image file');
        }

        return true;
    }
}
