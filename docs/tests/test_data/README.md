# Test Data

This directory contains test images and data for integration tests.

## Required Test Images

For comprehensive testing, please add the following test images:

- `test_image.jpg` - A sample image for object detection testing (640x480 or larger)
- Images should contain common objects like people, cars, animals, etc.

## Usage

Test images are used by:

- `test_backend_api.py` - For API endpoint testing

- `test_e2e.py` - For end-to-end workflow testing

## Example

You can download sample images from:

- COCO dataset: <https://cocodataset.org/>
- Or use your own images with common objects

Place test images in this directory before running tests with `--run-slow` flag.
