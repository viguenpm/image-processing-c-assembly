// C implementations of image processing functions

#include <stdio.h>
#include <stdlib.h>
#include <assert.h>
#include <sys/types.h>
#include "imgproc.h"

// TODO: define your helper functions here

//Gethe R value of a pixel
uint32_t get_r( uint32_t pixel ) {
  return (pixel >> 24) & 0xFF;
}
//Get the G value of a pixel
uint32_t get_g( uint32_t pixel ) {
  return (pixel >> 16) & 0xFF;
}
//Get the B value of a pixel
uint32_t get_b( uint32_t pixel ) {
  return (pixel >> 8) & 0xFF;
}
//Get the A value of a pixel
uint32_t get_a( uint32_t pixel ){
  return pixel & 0xFF;
}

/// Make a pixel value from its red, green, blue, and alpha components
uint32_t make_pixel( uint32_t r, uint32_t g, uint32_t b, uint32_t a ) {
  return (r << 24) | (g << 16) | (b << 8) | a;
}

// Calculate grayscale value of a pixel
uint32_t to_grayscale( uint32_t pixel ) {
  uint32_t r = get_r(pixel);
  uint32_t g = get_g(pixel);
  uint32_t b = get_b(pixel);
  uint32_t a = get_a(pixel);
  uint32_t y = (79 * r + 128 * g + 49 * b) / 256;
  return make_pixel(y, y, y, a);
}

// Returns the index of a pixel in an image given its column and row
int32_t compute_index( struct Image *img, int32_t col, int32_t row ) {
  return row * img->width + col;
}

// Calculate gradient factor for a pixel coordinate x for the fade transformation
int64_t gradient( int64_t x, int64_t n ) {
  int64_t tmp = (2000000000LL * x) / (1000000LL * n);
  int64_t diff = tmp - 1000LL;
  return 1000000LL - diff * diff;
}


// Convert input pixels to grayscale.
// This transformation always succeeds.
//
// Parameters:
//   input_img  - pointer to the input Image
//   output_img - pointer to the output Image (in which the transformed
//                pixels should be stored)
void imgproc_grayscale( struct Image *input_img, struct Image *output_img ) {
 
  uint32_t pixel = 0;
  uint32_t gray = 0;
  int index = 0;
  //Iterate through the dimensions of the input image
  for (int i = 0; i < input_img->height; i++) {
    for (int j = 0; j < input_img->width; j++) {
      index = compute_index(input_img, j, i);
      //Get the uint32_t pixel at the index
      pixel = input_img->data[index];
      //Convert the pixel to grayscale
      gray = to_grayscale(pixel);
      output_img->data[index] = gray;
    }
  }
}

// Render an output image containing 4 replicas of the original image,
// refered to as A, B, C, and D in the following diagram:
//
//   +---+---+
//   | A | B |
//   +---+---+
//   | C | D |
//   +---+---+
//
// The width and height of the output image are (respectively) twice
// the width and height of the input image.
//
// A is an exact copy of the original input image. B has only the
// red color component values of the input image, C has only the
// green color component values, and D has only the blue color component
// values.
//
// Each of the copies (A-D) should use the same alpha values as the
// original image.
//
// This transformation always succeeds.
//
// Parameters:
//   input_img - pointer to the input Image
//   output_img - pointer to the output Image (which will have
//                width and height twice the width/height of the
//                input image)
void imgproc_rgb( struct Image *input_img, struct Image *output_img ) {
  int inputw = input_img->width;
  int inputh = input_img->height;
  int outputw = output_img->width;

  for (int i = 0; i < inputh; i++) {
    for (int j = 0; j < inputw; j++) {

      uint32_t pixel = input_img->data[i * inputw + j];
      output_img->data[i * outputw + j] = pixel; // top-left quadrant
      output_img->data[i * outputw + (j + inputw)] = make_pixel(get_r(pixel), 0, 0, get_a(pixel)); // top-right quadrant
      output_img->data[(i + inputh) * outputw + j] = make_pixel(0, get_g(pixel), 0, get_a(pixel)); // bottom-left quadrant
      output_img->data[(i + inputh) * outputw + (j + inputw)] = make_pixel(0, 0, get_b(pixel), get_a(pixel)); // bottom-right quadrant
    }
  }
}

// Render a "faded" version of the input image.
//
// See the assignment description for an explanation of how this transformation
// should work.
//
// This transformation always succeeds.
//
// Parameters:
//   input_img - pointer to the input Image
//   output_img - pointer to the output Image
void imgproc_fade( struct Image *input_img, struct Image *output_img ) {
  for (int i = 0; i < input_img->height; i++) {
    int64_t rowf = gradient(i, input_img->height); // row gradient for pixel row i
    for (int j = 0; j < input_img->width; j++) {
      int64_t columnf = gradient(j, input_img->width); // column gradient for pixel column j
      uint32_t pixel = input_img->data[i * input_img->width + j];

      // fixed-point multiplication and rescaling
      uint32_t newr = (uint32_t)((rowf * columnf * get_r(pixel)) / 1000000000000LL);
      uint32_t newg = (uint32_t)((rowf * columnf * get_g(pixel)) / 1000000000000LL);
      uint32_t newb = (uint32_t)((rowf * columnf * get_b(pixel)) / 1000000000000LL);

      output_img->data[i * input_img->width + j] = make_pixel(newr, newg, newb, get_a(pixel));
    }
  }
}

// Render a "kaleidoscope" transformation of input_img in output_img.
// The input_img must be square, i.e., the width and height must be
// the same. Assume that the input image is divided into 8 "wedges"
// like this:
//
//    +----+----+
//    |\ A |   /|
//    | \  |  / |
//    |  \ | /  |
//    | B \|/   |
//    +----+----+
//    |   /|\   |
//    |  / | \  |
//    | /  |  \ |
//    |/   |   \|
//    +----+----+
//
// The wedge labeled "A" is the one that will be replicated 8 times
// in the output image. In the output image,
//
//    Wedge A will have exactly the same pixels as wedge A in
//    the input image, in the same positions.
//
//    Wedge B will have exactly the same pixels as wedge A, but the
//    column and row are transposed. (I.e., it is a reflection across
//    the diagonal.)
//
//    All other wedges are mirrored versions of A such that the overall
//    image is symmetrical across all four lines dividing the image
//    (vertical split, horizontal split, and the two diagonal splits.)
//
// Parameters:
//   input_img  - pointer to the input Image
//   output_img - pointer to the output Image (in which the transformed
//                pixels should be stored)
//
// Returns:
//   1 if successful, 0 if the transformation fails because the
//   width and height of input_img are not the same.
int imgproc_kaleidoscope( struct Image *input_img, struct Image *output_img ) {
  //check if input_img is square
  if (input_img->width == input_img->height) {
    int side = input_img->width;
    int odd_modifier = side % 2;
    //copy over wedge A and transpose into B
    for (int i = 0; i < side/2 + odd_modifier; i++) {
      for (int j = 0; j < side/2 + odd_modifier; j++) {
        //copy over wedge A pixels
        if (j >= i) { 
          output_img->data[i * side + j] = input_img->data[i * side + j];
        } else { //transpose wedge A pixels into wedge B
          output_img->data[i * side + j] = input_img->data[j * side + i];
        }
      }
    }
    //reflect wedges A and B across vertical split ignoring the first column of pixels
    for (int i = 0; i < side/2 + odd_modifier; i++) {
      for (int j = 0; j < side/2 ; j++) {
        output_img->data[i * side + (side - 1 - j)] = output_img->data[i * side + j + odd_modifier];
      }
    }
    //reflect top half of image to bottom half
    for (int i = 0; i < side/2; i++) {
      for (int j = 0; j < side; j++) {
        output_img->data[(side - 1 - i) * side + j] = output_img->data[(i + odd_modifier) * side + j];
      }
    }
    

  return 1;
  }
  return 0;
}
