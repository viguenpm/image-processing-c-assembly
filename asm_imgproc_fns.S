/*
 * x86-64 assembly language implementations of functions
 */

	.section .text

/* Offsets of struct Image fields */
#define IMAGE_WIDTH_OFFSET   0
#define IMAGE_HEIGHT_OFFSET  4
#define IMAGE_DATA_OFFSET    8

/*
 * TODO: define your helper functions here.
 * Don't forget to use the .globl directive to make
 * them visible to the test code.
 */

/*
 * uint32_t get_r(uint32_t pixel) C implementation
 *
 *Register use:
 * %edi - pixel value (input)
 *
 * Returns the red component of the pixel
 */
	.globl get_r
get_r:
	/*Prologue to create ABI-compliant stack frame*/
	pushq	%rbp			    //Save %rbp (Callee saved register)
	movq  	%rsp, %rbp			//Set up stack frame

	movl 	%edi, %eax		    //Move pixel to %eax

	shrl  	$24, %eax		    //Shift right 24 to isolate red
	movq  	%rbp, %rsp			//Restore stack pointer

	/*Epilogue to restore stack frame*/
	popq 	%rbp			//Restore %rbp
	ret						//Return in %eax (eax is the return register, lower 32 bits of rax)*/

/*
 * uint32_t get_g(uint32_t pixel) C implementation
 *
 * Register use:
 * %edi - pixel value (input)
 *
 *
 * Returns the green component of the pixel
 */
	.globl get_g
get_g:
	/*Prologue to create ABI-compliant stack frame*/
	pushq 	%rbp			    //Save %rbp (Callee saved register)
	movq 	%rsp, %rbp		    //Set up stack frame

	movl 	%edi, %eax	    	//Move pixel to %eax

	shrl 	$16, %eax		    //Shift right 16 bits to isolate green
	andl 	$0xff, %eax			//Mask to get the lowest 8 bits

	movq 	%rbp, %rsp		    //Restore stack pointer
	/*Epilogue to restore stack frame*/
	popq	 %rbp				//Restore %rbp
	ret							//Return in %eax


/*
 * uint32_t get_b(uint32_t pixel)
 * 
 * Register use:
 * %edi - pixel value (input)
 *
 * Returns the blue component of the pixel
 */
	.globl get_b
get_b:
	/*Prologue to create ABI-compliant stack frame*/
	pushq	%rbp			    //Save %rbp (Callee saved register)
	movq 	%rsp, %rbp		    //Set up stack frame

	movl 	%edi, %eax	  		//Move pixel to %eax

	shrl 	$8, %eax		    //Shift right 8 bits to isolate blue
	andl 	$0xff, %eax			//Mask to get the lowest 8 bits

	movq 	%rbp, %rsp		    //Restore stack pointer
	/*Epilogue to restore stack frame*/
	popq 	%rbp				//Restore %rbp
	ret							//Return in %eax

/*
 * uint32_t get_a(uint32_t pixel)
 *
 * Register use:
 * %edi - pixel value (input)
 *
 * Returns the alpha component (bits 0-7) of the pixel.
 */
	.globl get_a
get_a:
	/*Prologue to create ABI-compliant stack frame*/
	pushq	%rbp			    //Save %rbp (Callee saved register)
	movq 	%rsp, %rbp		    //Set up stack frame

	movl	%edi, %eax	   		//Move pixel to %eax

	andl 	$0xff, %eax			//Mask to get the lowest 8 bits

	movq 	%rbp, %rsp		    //Restore stack pointer
	/*Epilogue to restore stack frame*/
	popq 	%rbp				//Restore %rbp
	ret							//Return in %eax	
			

/*
 * uint32_t make_pixel(uint8_t r, uint8_t g, uint8_t b, uint8_t a)
 *
 * Register use:
 * %edi - r (input argument 1)
 * %esi - g (input argument 2)
 * %edx - b (input argument 3)
 * %ecx - a (input argument 4)
 * %r12d - temporary variable for shifted values
 *
 * Returns a 32-bit (8 byte) pixel value with the specified color components.
*/
	.globl make_pixel
make_pixel:
	/*Prologue to create ABI-compliant stack frame*/
	pushq 	%rbp			    //Save %rbp 
	pushq 	%r12				//Save %r12d (Callee saved register)
	movq 	%rsp, %rbp		    //Set up stack frame

	/*Create local variables for r, g, b, and a*/
	subq	 $16, %rsp			//Allocate 16 bytes of stack space
	movl	 %edi, -4(%rbp)		//Save r to local variable
	movl	 %esi, -8(%rbp)		//Save g to local variable
	movl	 %edx, -12(%rbp)	//Save b to local variable
	movl	 %ecx, -16(%rbp)	//Save a to local variable
	/*Shift r, g, b, and a to correct position*/
	movl 	-4(%rbp), %eax		//Move r into %eax
	sall 	$24, %eax			//Shift left 24 bits to make room for next 3 values
	movl 	%eax, %r12d         //Move r at correct position into %r12d

	movl 	-8(%rbp), %eax		//Move g into %eax
	sall 	$16, %eax			//Shift left 16 bits to make room for next 2 values
	orl		%r12d, %eax		    //Combine r and g
	movl 	%eax, %r12d			//Move r and g at correct position into %r12d

	movl 	-12(%rbp), %eax		//Move b into %eax
	sall 	$8, %eax			//Shift left 8 bits to make room for the next 1 value (last value)
	orl		%r12d, %eax			//Combine r, g, and b
	orl		-16(%rbp), %eax		//Combine r, g, b, and a

	addq 	$16, %rsp		    //Deallocate 4 bytes of stack space

	movq 	%rbp, %rsp		    //Restore stack pointer
	/*Epilogue to restore stack frame*/
	popq 	%r12				//Restore %r12d
	popq 	%rbp				//Restore %rbp
	ret							//Return in %eax*/

/*
 * uint32_t to_grayscale(uint32_t pixel)
*/
	.globl to_grayscale
to_grayscale:
	/*Prologue to create ABI-compliant stack frame*/
	pushq 	%rbp				//Save base pointer
	movq 	%rsp, %rbp			//Set base pointer to current stack pointer

	subq	 $20, %rsp			//Allocate 20 bytes of space for local variables
	/*Do calculations on red components of grayscale*/
	movl	 %edi, -4(%rbp)		//Save pixel to local variable
	call	 get_r				//Get red component of pixel
	imul	 $79, %eax	    	//Multiply red component by 79
	movl	 %eax, -8(%rbp)		//Save altered red component to local variable

	movl 	-8(%rbp), %edx		//Move altered red component into %edx for addition

	/*Do calculations on green components of grayscale*/
	call  	 get_g				//Get green component
	imul	 $128, %eax		    //Multiply green component by 128
	movl	 %eax, -12(%rbp)	//Save altered green component to local variable
	addl 	-12(%rbp), %edx		//Add altered red component to altered green component

	/*Do calculations on blue components of grayscale*/
	call	get_b				//Get green component
	imul	 $49, %eax		    //Multiply blue component by 49
	movl	 %eax, -16(%rbp)	//Save altered blue component to local variable
	addl 	-16(%rbp), %edx		//Add altered blue component to altered red and green components


	/*Calculate average of red, green, and blue components*/
	shrl	 $8, %edx			//Shift right 8 bits to average (divide by 256)
	movl	 %edx, %eax			//Move grayscale val into %eax
	movl     %eax, -20(%rbp)	//Save grayscale val to local variable

	/*Get the alpha component of the pixel*/
	call	 get_a				//Get alpha component
	movl	 %eax, %ecx			//Move alpha component into %ecx
	movl	 -20(%rbp), %eax	//Move grayscale val back into %eax

	/*Create pixel with grayscaled value*/
	movl	 %eax, %edi			//Move grayscale val into %edi for r
	movl	 %eax, %esi			//Move grayscale val into %esi for g
	movl     %eax, %edx			//Move grayscale val into %edx for b
	call     make_pixel		    //Create pixel with grayscale val

	/*Epilogue to restore stack frame*/
	addq 	$20, %rsp		    //Deallocate 20 bytes of stack space

	movq 	%rbp, %rsp		    //Restore stack pointer
	popq 	%rbp				//Restore %rbp

	ret							//Return in %eax*/

/*
 * int32_t compute_index( struct Image *img, int32_t col, int32_t row )
*/
	.globl compute_index
compute_index:
	/*Prologue to create ABI-compliant stack frame*/
	pushq	%rbp                //Save old base pointer
	movq	%rsp, %rbp          //Set up new base pointer
	subq	$16, %rsp           //Allocate 16 bytes of stack space

	/*Load image ptr, column, and row into local variables*/
	movq	%rdi, -8(%rbp)      //Store struct pointer argument in local variable 
	movl	%esi, -12(%rbp)     //Store column in loacl variable
	movl	%edx, -16(%rbp)     //Store row in local variable

	/*Compute the index*/
	movq	-8(%rbp), %rax      //Load image struct ptr into %rax 
	movl	(%rax), %eax        //Dereference struct pointer (load width, width is first field)
	imull	-16(%rbp), %eax     //Multiply width by the row
	movl	-12(%rbp), %ecx     //Put column value in %ecx
	addl	%ecx, %eax          //Add width*row result to column

	/*Epilogue to restore stack frame*/
	addq	$16, %rsp           //Deallocate 16 bytes of stack space
	popq	%rbp                //Restore base pointer
	ret                         //Return result*/

/*
 * int64_t gradient( int64_t x, int64_t n )
*/
	.globl gradient
gradient:
	movq	%rdi, %rax          // Compute numerator: rax = x
	imulq	$2000000000, %rax   // Compute numerator: rax = 2000000000 * x

	movq	%rsi, %rcx          // Compute denominator: rcx = n
	imulq	$1000000, %rcx      // Compute denominator: rcx = 1000000 * n

	cqto                   		// Sign-extend rax into rdx:rax
	idivq	%rcx            	// Divide rdx:rax by rcx

	movq	%rax, %rcx         // Copy tmp into rcx for diff computation
	subq	$1000, %rcx        // rcx = tmp - 1000
	imulq	%rcx, %rcx         // rcx = diff * diff

	movq	$1000000, %rdx     // Compute final result: rdx = 1000000
	subq	%rcx, %rdx         // Compute final result: rdx = 1000000 - (diff * diff)

	movq	%rdx, %rax         // Return final result: rax = final result
	ret


/*
 * Implementations of API functions
 */

/*
 * Render an output image containing 4 copies of the original image,
 * refered to as A, B, C, and D in the following diagram:
 *
 *   +---+---+
 *   | A | B |
 *   +---+---+
 *   | C | D |
 *   +---+---+
 *
 * The width and height of the output image are (respectively) twice
 * the width and height of the input image.
 *
 * A is an exact copy of the original input image. B has only the
 * red color component values of the input image, C has only the
 * green color component values, and D has only the blue color component
 * values.
 *
 * Each of the copies (A-D) should use the same alpha values as the
 * original image.
 *
 * This transformation always succeeds.
 *
 * Parameters:
 *   %rdi - pointer to the input Image
 *   %rsi - pointer to the output Image (which will have
 *          width and height twice the width/height of the
 *          input image)
 */
	.globl	imgproc_rgb
imgproc_rgb:
	/* Prologue: set up ABI-compliant stack frame and save callee-saved registers */
	pushq	%rbp                   // Save base pointer
	movq	%rsp, %rbp             // Set base pointer to current stack pointer
	pushq	%r12                   // Save r12 (temporary register)
	pushq	%rbx                   // Save rbx (for data pointers)
	subq	$48, %rsp              // Allocate 48 bytes for local variables

	/* Save function arguments */
	movq	%rdi, -56(%rbp)       // Store input_img pointer
	movq	%rsi, -64(%rbp)       // Store output_img pointer

	/* Load input image dimensions */
	movq	-56(%rbp), %rax       // rax = input_img pointer
	movl	(%rax), %eax         // Load inputw from offset 0
	movl	%eax, -28(%rbp)       // Save inputw
	movq	-56(%rbp), %rax
	movl	4(%rax), %eax        // Load inputh from offset 4
	movl	%eax, -32(%rbp)       // Save inputh

	/* Load output image width */
	movq	-64(%rbp), %rax       // rax = output_img pointer
	movl	(%rax), %eax         // Load outputw from offset 0
	movl	%eax, -36(%rbp)       // Save outputw

	/* Initialize outer loop index: i = 0 */
	movl	$0, -20(%rbp)

	/* Outer loop condition: while (i < inputh) */
.outer_loop_cond:
	movl	-32(%rbp), %eax      // eax = inputh
	cmpl	%eax, -20(%rbp)      // compare i with inputh
	jge		.function_done       // if i >= inputh, exit

	/* Initialize inner loop index: j = 0 */
	movl	$0, -24(%rbp)

	/* Inner loop condition: while (j < inputw) */
.inner_loop_cond:
	movl	-28(%rbp), %eax      // eax = inputw
	cmpl	%eax, -24(%rbp)      // compare j with inputw
	jl		.pixel_ops          // if j < inputw, process pixel
.inner_loop_end:
	/* End of inner loop: increment outer loop index and loop */
	addl	$1, -20(%rbp)        // i++
	jmp		.outer_loop_cond     // Check outer loop condition

.pixel_ops:
	/* Compute input index = i * inputw + j */
	movl	-20(%rbp), %eax      // eax = i
	imull	-28(%rbp), %eax      // eax = i * inputw
	addl	-24(%rbp), %eax      // eax = i * inputw + j
	movl	%eax, %r12d         // r12d = computed input index

	/* Compute byte offset for input pixel: offset = input index * 4 */
	movl	%r12d, %ecx         // ecx = input index
	sall	$2, %ecx            // ecx = byte offset

	/* Access the pixel from input_img->data */
	movq	-56(%rbp), %rax      // rax = input_img pointer
	movq	8(%rax), %rax        // rax = input_img->data pointer
	addq	%rcx, %rax          // rax = address of desired pixel
	movl	(%rax), %eax        // eax = pixel value
	movl	%eax, -40(%rbp)      // Save pixel value

	/* --- Top-Left Quadrant: copy pixel directly --- */
	/* Compute output index = i * outputw + j */
	movl	-20(%rbp), %eax      // eax = i
	imull	-36(%rbp), %eax      // eax = i * outputw
	addl	-24(%rbp), %eax      // eax = i * outputw + j
	/* Compute byte offset = output index * 4 */
	movl	%eax, %ecx          // ecx = top-left output index
	sall	$2, %ecx            // ecx = byte offset
	/* Store original pixel into top-left quadrant */
	movq	-64(%rbp), %rax      // rax = output_img pointer
	movq	8(%rax), %rax        // rax = output_img->data pointer
	movl	-40(%rbp), %edx      // edx = pixel value
	movl	%edx, (%rax, %rcx, 1)

	/* --- Top-Right Quadrant: use red component only --- */
	/* Compute output index = i * outputw + (j + inputw) */
	movl	-20(%rbp), %eax      // eax = i
	imull	-36(%rbp), %eax      // eax = i * outputw
	movl	-24(%rbp), %ecx      // ecx = j
	addl	-28(%rbp), %ecx      // ecx = j + inputw
	addl	%ecx, %eax          // eax = i * outputw + (j + inputw)
	movl	%eax, -12(%rbp)      // Save top-right output index
	/* Compute byte offset = (top-right index) * 4 */
	movl	-12(%rbp), %eax      // eax = top-right output index
	movl	%eax, %ecx          // ecx = output index
	sall	$2, %ecx            // ecx = byte offset
	/* Prepare pixel for top-right quadrant: make_pixel(get_r(pixel), 0, 0, get_a(pixel)) */
	movl	-40(%rbp), %edi      // edi = original pixel
	call	get_r               // get_r returns red in eax
	movl	%eax, %r12d         // r12d = red component
	movl	-40(%rbp), %edi      // reload pixel into edi
	call	get_a               // get_a returns alpha in eax
	/* Set up make_pixel: red in edi, green = 0, blue = 0, alpha in ecx */
	movl	%r12d, %edi         // edi = red component
	xorl	%esi, %esi          // esi = 0 (green)
	xorl	%edx, %edx          // edx = 0 (blue)
	movl	%eax, %ecx          // ecx = alpha component
	call	make_pixel          // new top-right pixel in eax
	movl	%eax, %r12d         // Save new top-right pixel
	/* Store new pixel into top-right quadrant */
	movl	-12(%rbp), %eax      // Load top-right output index
	movl	%eax, %ecx          // ecx = output index
	sall	$2, %ecx            // ecx = byte offset
	movq	-64(%rbp), %rax      // rax = output_img pointer
	movq	8(%rax), %rax        // rax = output_img->data pointer
	movl	%r12d, (%rax, %rcx, 1)

	/* --- Bottom-Left Quadrant: use green component only --- */
	/* Compute output index = (i + inputh) * outputw + j */
	movl	-20(%rbp), %eax      // eax = i
	addl	-32(%rbp), %eax      // eax = i + inputh
	imull	-36(%rbp), %eax      // eax = (i + inputh) * outputw
	addl	-24(%rbp), %eax      // eax = (i + inputh) * outputw + j
	movl	%eax, -16(%rbp)      // Save bottom-left output index
	/* Compute byte offset = (bottom-left index) * 4 */
	movl	-16(%rbp), %eax      // eax = bottom-left output index
	movl	%eax, %ecx          // ecx = output index
	sall	$2, %ecx            // ecx = byte offset
	/* Prepare pixel for bottom-left quadrant: make_pixel(0, get_g(pixel), 0, get_a(pixel)) */
	movl	-40(%rbp), %edi      // edi = original pixel
	call	get_g               // get_g returns green in eax
	movl	%eax, %r12d         // r12d = green component
	movl	-40(%rbp), %edi      // reload pixel into edi
	call	get_a               // get_a returns alpha in eax
	xorl	%edi, %edi          // edi = 0 (red)
	movl	%r12d, %esi         // esi = green component
	xorl	%edx, %edx          // edx = 0 (blue)
	movl	%eax, %ecx          // ecx = alpha component
	call	make_pixel          // new bottom-left pixel in eax
	movl	%eax, %r12d         // Save new bottom-left pixel
	/* Store new pixel into bottom-left quadrant */
	movl	-16(%rbp), %eax      // Load bottom-left output index
	movl	%eax, %ecx          // ecx = output index
	sall	$2, %ecx            // ecx = byte offset
	movq	-64(%rbp), %rax      // rax = output_img pointer
	movq	8(%rax), %rax        // rax = output_img->data pointer
	movl	%r12d, (%rax, %rcx, 1)

	/* --- Bottom-Right Quadrant: use blue component only --- */
	/* Compute output index = (i + inputh) * outputw + (j + inputw) */
	movl	-20(%rbp), %eax      // eax = i
	addl	-32(%rbp), %eax      // eax = i + inputh
	imull	-36(%rbp), %eax      // eax = (i + inputh) * outputw
	movl	-24(%rbp), %ecx      // ecx = j
	addl	-28(%rbp), %ecx      // ecx = j + inputw
	addl	%ecx, %eax          // eax = (i + inputh) * outputw + (j + inputw)
	movl	%eax, -44(%rbp)      // Save bottom-right output index
	/* Compute byte offset = (bottom-right index) * 4 */
	movl	-44(%rbp), %eax      // eax = bottom-right output index
	movl	%eax, %ecx          // ecx = output index
	sall	$2, %ecx            // ecx = byte offset
	/* Prepare pixel for bottom-right quadrant: make_pixel(0, 0, get_b(pixel), get_a(pixel)) */
	movl	-40(%rbp), %edi      // edi = original pixel
	call	get_b               // get_b returns blue in eax
	movl	%eax, %r12d         // r12d = blue component
	movl	-40(%rbp), %edi      // reload pixel into edi
	call	get_a               // get_a returns alpha in eax
	xorl	%edi, %edi          // edi = 0 (red)
	xorl	%esi, %esi          // esi = 0 (green)
	movl	%r12d, %edx         // edx = blue component
	movl	%eax, %ecx          // ecx = alpha component
	call	make_pixel          // new bottom-right pixel in eax
	movl	%eax, %r12d         // Save new bottom-right pixel
	/* Store new pixel into bottom-right quadrant */
	movl	-44(%rbp), %eax      // Load bottom-right output index
	movl	%eax, %ecx          // ecx = output index
	sall	$2, %ecx            // ecx = byte offset
	movq	-64(%rbp), %rax      // rax = output_img pointer
	movq	8(%rax), %rax        // rax = output_img->data pointer
	movl	%r12d, (%rax, %rcx, 1)

	/* Increment inner loop index: j++ */
	addl	$1, -24(%rbp)
	/* Check inner loop condition: if (j < inputw) repeat inner loop */
	movl	-28(%rbp), %eax      // eax = inputw
	cmpl	%eax, -24(%rbp)      // compare j with inputw
	jl		.inner_loop_cond
	/* End of inner loop; increment outer loop index: i++ */
	addl	$1, -20(%rbp)
	/* Check outer loop condition: if (i < inputh) repeat outer loop */
	movl	-32(%rbp), %eax      // eax = inputh
	cmpl	%eax, -20(%rbp)      // compare i with inputh
	jl		.outer_loop_cond

.function_done:
	/* Epilogue: restore stack frame and callee-saved registers */
	addq	$48, %rsp
	popq	%rbx
	popq	%r12
	popq	%rbp
	ret

/*
 * void imgproc_grayscale( struct Image *input_img, struct Image *output_img );
 *
 * Transform image by converting each pixel to grayscale.
 * This transformation always succeeds.
 *
 * Parameters:
 *   %rdi - pointer to original struct Image
 *   %rsi - pointer to output struct Image
 */
	.globl imgproc_grayscale

imgproc_grayscale:
	/* Prologue to create ABI-compliant stack frame */
	pushq	%rbp            // Save the base pointer (callee-saved register)
	movq	%rsp, %rbp      // Set the base pointer to the current stack pointer
	pushq   %rbx            // Save the callee-saved register %rbx for pixel values
	pushq   %r12           	// Save the callee-saved register %r12 for computed grayscale values
	pushq   %r13  			//Save the callee-saved register %r13 for computed indicies
	pushq	%r14			//Save the callee-saved register %r14 for input image ptr
	pushq 	%r15			//Save the callee-saved register %r15 for output image ptr

	subq	$8, %rsp		// Allocate 8 bytes of stack space for local variables

	/* Save arguments in the stack */
	movq	%rdi, %r14		// Store the input image pointer (1st argument) 
	movq	%rsi, %r15		// Store the output image pointer (2nd argument) 

	movl	$0, -4(%rbp)    // Initialize the row index (i = 0)

	jmp	.LrowLoopCondition  // Jump to the outer loop condition

.LcolumnLoopStart:
	/* Inner loop setup */
	movl	$0, -8(%rbp)   				 // Initialize the column index (j = 0)
	jmp	.LcolumnLoopCondition            // Jump to the inner loop condition

.LperformPixelOperations:
	/* Compute the index with the given row and column */
	movl	-4(%rbp), %edx		// Load the row index (i) into %edx (3rd arg)
	movl	-8(%rbp), %esi  	// Load the column index (j) into %ecx (2nd arg)
	movq	%r14, %rdi 			// Load the input image pointer into %rax (1st arg)

	call	compute_index   	// Call compute_index to get pixel index

	/* Store the computed index */
	movl	%eax, %r13d 		// Store the computed index in %r13d

	/* Access the pixel at the computed index */
	movq	%r14, %rax 						// Load the input image pointer into %rax
	movq	IMAGE_DATA_OFFSET(%rax), %rax   // Load the pixel data pointer (offset 8 in the image struct) into %rax
	movl	%r13d, %edx 					// Load the computed index into %edx
	movslq	%edx, %rdx      				// Sign-extend the index to 64 bits
	salq	$2, %rdx        				// Multiply the index by 4 (assuming 4 bytes per pixel)
	addq	%rdx, %rax      				// Add the offset to the pixel data pointer to get the pixel address
	movl	(%rax), %eax    				// Load the pixel value into %eax
	movl	%eax, %ebx 						// Store the pixel value in %ebx

	/* Convert the pixel to grayscale */
	movl	%ebx, %edi 						// Move the pixel value into %edi (1st arg)
	call	to_grayscale  					// Call to_grayscale to convert the pixel to grayscale
	movl	%eax, %r12d 					// Store the grayscale value in %r12d

	/* Store the grayscale value in the output image */
	movq	%r15, %rax 						// Load the output image pointer into %rax
	movq	IMAGE_DATA_OFFSET(%rax), %rax   // Load the output pixel data pointer (offset 8 in the image struct) into %rax
	movl	%r13d, %edx 					// Load the computed index into %edx
	movslq	%edx, %rdx      				// Sign-extend the index to 64 bits
	salq	$2, %rdx       					// Multiply the index by 4 (assuming 4 bytes per pixel)
	addq	%rax, %rdx      				// Add the offset to the output pixel data pointer to get the pixel address
	movl	%r12d, %eax 					// Load the grayscale value into %eax
	movl	%eax, (%rdx)    				// Store the grayscale value in the output image

	/* Increment the column index (j++) */
	incl	-8(%rbp)    					// Increment the column index (j)

.LcolumnLoopCondition:
	/* Inner loop condition */
	movq	%r14, %rax 								// Load the input image pointer into %rax
	movl	IMAGE_WIDTH_OFFSET(%rax), %eax  		// Load the width of the image (offset 0 in the image struct) into %eax
	cmpl	%eax, -8(%rbp)  						// Compare the column index (j) with the width
	jl	.LperformPixelOperations            		// If j < width, repeat the inner loop

	/* Increment the row index (i++) */
	addl	$1, -4(%rbp)    						// Increment the row index (i)

.LrowLoopCondition:
	/* Outer loop condition */
	movq	%r14, %rax 								// Load the input image pointer into %rax
	movl	IMAGE_HEIGHT_OFFSET(%rax), %eax   		// Load the height of the image (offset 4 in the image struct) into %eax
	cmpl	%eax, -4(%rbp)  						// Compare the row index (i) with the height
	jl	.LcolumnLoopStart             				// If i < height, repeat the outer loop

	/* Epilogue to restore the stack frame */
	movq	%rbp, %rsp      // Restore the stack pointer
	popq	%rbp            // Restore the base pointer
	ret                     // Return from the function

/*
 * Render a "faded" version of the input image.
 *
 * See the assignment description for an explanation of how this transformation
 * should work.
 *
 * This transformation always succeeds.
 *
 * Parameters:
 *   %rdi - pointer to the input Image
 *   %rsi - pointer to the output Image
 */
	.globl imgproc_fade
imgproc_fade:
	// Prologue: set up stack frame and save registers
	pushq	%rbp					// Save base pointer
	movq	%rsp, %rbp				// Establish stack frame
	pushq	%rbx					// Save %rbx (temporary multiplier)
	subq	$64, %rsp				// Allocate 64 bytes for local variables

	// Save arguments:
	movq	%rdi, -64(%rbp) 		// input_img pointer
	movq	%rsi, -72(%rbp)			// output_img pointer

	movl	$0, -12(%rbp)			// row index = 0
	jmp	.Lrow_cond             		// Jump to row loop condition

.Lrow_loop:
	// Compute row gradient
	movq	-64(%rbp), %rax			// Load input_img pointer
	movl	4(%rax), %eax			// Get image height
	movslq	%eax, %rdx				// rdx = height (extended to 64-bit)

	// Load current row index
	movl	-12(%rbp), %eax			// row index
	cltq							// Convert row to 64-bit in rax

	// Set up gradient arguments
	movq	%rdx, %rsi				// Set n = height
	movq	%rax, %rdi				// Set x = row
	call	gradient				// Call gradient(row, height)
	movq	%rax, -24(%rbp)			// Store row_grad at -24(%rbp)

	// Initialize inner loop index
	movl	$0, -16(%rbp)			// col index = 0
	jmp	.Lcol_cond					// Jump to column loop condition

.Lcol_loop:
	// Compute column gradient
	movq	-64(%rbp), %rax			// Load input_img pointer
	movl	(%rax), %eax			// Get image width
	movslq	%eax, %rdx				// rdx = width (extended to 64-bit)

	// Load current col index
	movl	-16(%rbp), %eax			// col index
	cltq							// Convert col to 64-bit in rax

	// Set up gradient arguments
	movq	%rdx, %rsi				// Set n = width
	movq	%rax, %rdi				// Set x = col
	call	gradient				// Call gradient(col, width)
	movq	%rax, -32(%rbp)			// Store col_grad at -32(%rbp)

	// Compute pixel address
	movq	-64(%rbp), %rax			// Load input_img pointer
	movq	8(%rax), %rdx			// rdx = input_img->data pointer

	// Compute index = row * width + col
	movq	-64(%rbp), %rax			// Reload input_img pointer
	movl	(%rax), %eax			// Get image width
	imull	-12(%rbp), %eax			// Multiply: row * width
	movl	%eax, %ecx				// ecx = row_offset = row * width
	movl	-16(%rbp), %eax			// Load current col index
	addl	%ecx, %eax				// index = row*width + col
	cltq							// Extend index to 64-bit (in rax)
	salq	$2, %rax				// Multiply index by 4 (4 bytes per pixel)
	addq	%rdx, %rax				// Pixel address = input_img->data + (index * 4)
	movl	(%rax), %eax			// Load pixel value
	movl	%eax, -36(%rbp)			// Store pixel at -36(%rbp)

	// Compute combined gradient factor
	movq	-24(%rbp), %rax			// Load row_grad from -24(%rbp)
	imulq	-32(%rbp), %rax 		// Multiply by col_grad from -32(%rbp)
	movq	%rax, %rbx				// Save comb in %rbx

	// Process red channel: faded_red = scale( get_r(pixel) * comb )
	movl	-36(%rbp), %eax			// Load pixel (from -36(%rbp))
	movl	%eax, %edi				// Set argument for get_r(pixel)
	call	get_r					// Call get_r; returns red component in %eax
	imulq	%rax, %rbx				// Multiply red component by comb (in %rbx)
	movq	%rbx, %rcx				// Copy product into %rcx for scaling
	movabsq	$2535301200456458803, %rdx	// Load scaling constant into %rdx
	movq	%rcx, %rax				// Copy product into %rax
	imulq	%rdx					// Multiply product * constant; result in rdx:rax
	movq	%rdx, %rax				// Use high 64 bits as scaled result
	sarq	$37, %rax				// Scale down by shifting right 37 bits
	sarq	$63, %rcx				// Adjust sign by shifting right 63 bits
	subq	%rcx, %rax				// Final faded red value in %rax
	movl	%eax, -40(%rbp)			// Store faded_red at -40(%rbp)

	// Recompute comb for green:
	movq	-24(%rbp), %rax			// Load row_grad from -24(%rbp)
	imulq	-32(%rbp), %rax			// Multiply by col_grad from -32(%rbp)
	movq	%rax, %rbx				// Save new comb in %rbx
	movl	-36(%rbp), %eax			// Load pixel (from -36(%rbp))
	movl	%eax, %edi				// Set argument for get_g(pixel)
	call	get_g 					// Call get_g; returns green component in %eax
	imulq	%rax, %rbx				// Multiply green component by comb (in %rbx)
	movq	%rbx, %rcx				// Copy product into %rcx for scaling
	movabsq	$2535301200456458803, %rdx	// Load scaling constant into %rdx
	movq	%rcx, %rax				// Copy product into %rax
	imulq	%rdx					// Multiply for scaling
	movq	%rdx, %rax				// Use high 64 bits as scaled result
	sarq	$37, %rax				// Scale down by shifting right 37 bits
	sarq	$63, %rcx				// Adjust sign by shifting right 63 bits
	subq	%rcx, %rax				// Final faded green value in %rax
	movl	%eax, -44(%rbp)			// Store faded_green at -44(%rbp)

	// Recompute comb for blue:
	movq	-24(%rbp), %rax			// Load row_grad from -24(%rbp)
	imulq	-32(%rbp), %rax			// Multiply by col_grad from -32(%rbp)
	movq	%rax, %rbx				// Save new comb in %rbx
	movl	-36(%rbp), %eax			// Load pixel (from -36(%rbp))
	movl	%eax, %edi				// Set argument for get_b(pixel)
	call	get_b					// Call get_b; returns blue component in %eax
	imulq	%rax, %rbx				// Multiply blue component by comb (in %rbx)
	movq	%rbx, %rcx				// Copy product into %rcx for scaling
	movabsq	$2535301200456458803, %rdx	// Load scaling constant into %rdx
	movq	%rcx, %rax				// Copy product into %rax
	imulq	%rdx					// Multiply for scaling
	movq	%rdx, %rax				// Use high 64 bits as scaled result
	sarq	$37, %rax				// Scale down (shift right 37 bits)
	sarq	$63, %rcx				// Adjust sign (shift right 63 bits)
	subq	%rcx, %rax				// Final faded blue value in %rax
	movl	%eax, -48(%rbp)			// Store faded_blue at -48(%rbp)

	// Process alpha channel
	movl	-36(%rbp), %eax			// Load pixel (from -36(%rbp))
	movl	%eax, %edi				// Set argument for get_a(pixel)
	call	get_a					// Call get_a; returns alpha in %eax
	movl	%eax, %ecx				// Store alpha in %ecx

	// Compute output pixel address
	movq	-72(%rbp), %rax			// Load output_img pointer
	movq	8(%rax), %rdx			// rdx = output_img->data pointer

	// Compute index
	movq	-64(%rbp), %rax			// Load input_img pointer
	movl	(%rax), %eax			// Get image width
	imull	-12(%rbp), %eax			// Compute row * width
	movl	%eax, %esi				// esi = row_offset = row * width
	movl	-16(%rbp), %eax			// Load current col index
	addl	%esi, %eax				// index = row*width + col
	cltq							// Extend index to 64-bit
	salq	$2, %rax				// Multiply index by 4 (4 bytes per pixel)
	leaq	(%rdx,%rax), %rbx		// Compute output pixel address, stored in %rbx

	// Build faded pixel using make_pixel
	movl	-40(%rbp), %eax			// Load faded_red from -40(%rbp)
	movl	%eax, %edi				// Set red argument for make_pixel
	movl	-44(%rbp), %esi			// Set green argument
	movl	-48(%rbp), %edx			// Set blue argument
	call	make_pixel				// Call make_pixel; result in %eax
	movl	%eax, (%rbx)			// Store faded pixel at computed output address

	// Increment inner loop index
	addl	$1, -16(%rbp)			// col++

.Lcol_cond:
	movq	-64(%rbp), %rax			// Reload input_img pointer
	movl	(%rax), %eax			// Get image width
	cmpl	%eax, -16(%rbp)			// Compare col with width
	jl	.Lcol_loop					// If col < width, continue inner loop

	// Increment outer loop index
	addl	$1, -12(%rbp)			// row++

.Lrow_cond:
	movq	-64(%rbp), %rax			// Reload input_img pointer
	movl	4(%rax), %eax 			// Get image height
	cmpl	%eax, -12(%rbp)			// Compare row with height
	jl	.Lrow_loop					// If row < height, continue outer loop

	// Epilogue: restore registers and return
	leave							// Restore stack frame and registers
	ret

/*
 * Render a "kaleidoscope" transformation of input_img in output_img.
 * The input_img must be square, i.e., the width and height must be
 * the same. Assume that the input image is divided into 8 "wedges"
 * like this:
 *
 *    +----+----+
 *    |\ A |   /|
 *    | \  |  / |
 *    |  \ | /  |
 *    | B \|/   |
 *    +----+----+
 *    |   /|\   |
 *    |  / | \  |
 *    | /  |  \ |
 *    |/   |   \|
 *    +----+----+
 *
 * The wedge labeled "A" is the one that will be replicated 8 times
 * in the output image. In the output image,
 *
 *    Wedge A will have exactly the same pixels as wedge A in
 *    the input image, in the same positions.
 *
 *    Wedge B will have exactly the same pixels as wedge A, but the
 *    column and row are transposed. (I.e., it is a reflection across
 *    the diagonal.)
 *
 *    All other wedges are mirrored versions of A such that the overall
 *    image is symmetrical across all four lines dividing the image
 *    (vertical split, horizontal split, and the two diagonal splits.)
 *
 * Parameters:
 *   input_img  - pointer to the input Image
 *   output_img - pointer to the output Image (in which the transformed
 *                pixels should be stored)
 *
 * Returns:
 *   1 if successful, 0 if the transformation fails because the
 *   width and height of input_img are not the same.
 */
	.globl imgproc_kaleidoscope
imgproc_kaleidoscope:
	/*Prologue: set up stack frame and save registers */
	pushq	%rbp                  // Save the base pointer
	movq	%rsp, %rbp            // Set the base pointer to the current stack pointer

	/* Save the registers that will be used */
	pushq	%rbx 	// Save callee saved register for pixel values
	pushq	%r12	// Save callee saved register for computed indicies
	pushq	%r13    // Save callee saved register for odd modifier
	pushq	%r14	// Save callee saved register for input_img pointer
	pushq	%r15	// Save callee saved register for output_img pointer
	
	movq	%rdi, %r14       // Save the first argument (pointer to struct/array) on the stack
	movq	%rsi, %r15       // Save the second argument (pointer to struct/array) on the stack
	
	/*Compare the width and the height of the input image*/
	movl	IMAGE_WIDTH_OFFSET(%r14), %edx          // Load the width into %edx
	movl	IMAGE_HEIGHT_OFFSET(%r14), %eax         // Load the height into %eax
	cmpl	%eax, %edx            					// Compare the first and second elements
	jne	.LnotSquareImage                			// If they are not equal then exit(return 0)

	/*Continue if square*/
	movl	(%r14), %eax          // Load the side into %eax
	movl	%eax, %r8d   		  // Save the side into %r8d

	/*Calculate (size % 2) for odd modifier and store it in %r13d*/
	movl %r8d, %edx 				// Load the side into %edx 
	andl	$1, %edx            	// Mask to get the last bit (size % 2)
	movl	%edx, %r13d         	// Save the result (size % 2) in %r13d

	/*Calculate (size / 2) and store it in %r9d*/
	movl	%r8d, %eax          // Load the side into %eax
	sarl $1, %eax             	// Divide by 2
	movl	%eax, %r9d          // Save the result (size / 2) in %r9d
	
	/*Begin loop logic*/
	movl	$0, -4(%rbp)          // Initialize row iteration variable (i = 0)
	jmp	.LtransposeRowLoop        // Jump to the outer loop

.LtransposeRowLoop:
	movl	$0, -8(%rbp)          // Initialize column iteration variable (j = 0)
	jmp	.LtransposePixels         // Jump to the inner loop 

.LtransposePixels:
	/*Transpose the pixels or copy pixels to output*/
	movl	-8(%rbp), %eax        // Load j into %eax
	cmpl	-4(%rbp), %eax        // Compare j with i

	jl	.CopyUpperTriangle     // If j < i, jump to CopyUpperTriangle

	/*Copy pixels to output*/

	/* Compute the index with the given row and column */
	movl	-4(%rbp), %edx		// Load the row index (i) into %edx (3rd arg)
	movl	-8(%rbp), %esi  	// Load the column index (j) into %esi (2nd arg)
	movq	%r14, %rdi 			// Load the input image pointer into %rdi (1st arg)

	call	compute_index   	// Call compute_index to get pixel index

	/* Store the computed index */
	movl	%eax, %r12d 		// Store the computed index in %r12d

	/*Access input image pixel location*/
	movq	IMAGE_DATA_OFFSET(%r14), %rdx  // Load the pointer to the data array

	cltq                        	// Sign extend %eax to %rax
	salq	$2, %rax             	// Multiply by 4 (sizeof(int))
	leaq	(%rdx,%rax), %rcx     	// Calculate the address of the pixel
	
	/*Access output image pixel location*/
	movq	IMAGE_DATA_OFFSET(%r15), %rdx       // Load the pointer to the outtput image data
	movl   %r12d, %eax          				// Load the computed index into %eax
	cltq                       	 				// Sign extend %eax to %rax
	salq	$2, %rax              				// Multiply by 4 (sizeof(int))
	addq	%rax, %rdx            				// Calculate the address of the output pixel 
	movl	(%rcx), %eax          				// Load the original pixel
	movl	%eax, (%rdx)         				// Store input pixel in the output image

	jmp	.IncrementJ            // Jump to IncrementJ

.CopyUpperTriangle:
	/*Copy element from source to destination (upper triangle)*/
	/*Access input image pixel location*/
	movq	IMAGE_DATA_OFFSET(%r14), %rdx       // Load the pointer to the input image data
	movl	-8(%rbp), %eax       				// Load j into %eax
	imull	%r8d, %eax     						// Multiply j by size (j * size)
	movl	%eax, %ecx            				// Save the result in %ecx
	movl	-4(%rbp), %eax        				// Load i into %eax
	addl	%ecx, %eax            				// Calculate (j * size + i)
	cltq                        				// Sign extend %eax to %rax

	salq	$2, %rax              // Multiply by 4 (sizeof(int))
	leaq	(%rdx,%rax), %rcx     // Calculate the address of the source element

	/*Access output image pixel location*/
	movq	IMAGE_DATA_OFFSET(%r15), %rdx       // Load the pointer to the ouput image data
	movl	-4(%rbp), %eax       				// Load i into %eax
	imull	%r8d, %eax      					// Multiply i by size (i * size)
	movl	%eax, %esi            				// Save the result in %esi
	movl	-8(%rbp), %eax       				// Load j into %eax
	addl	%esi, %eax            				// Calculate (i * size + j)
	cltq                        				// Sign extend %eax to %rax
	salq	$2, %rax              				// Multiply by 4 (sizeof(int))
	addq	%rax, %rdx            				// Calculate the address of the ouput image pixel
	movl	(%rcx), %eax          				// Load the input image pixel
	movl	%eax, (%rdx)          				// Store the input image pixel in the output image

.IncrementJ:
	addl	$1, -8(%rbp)          // Increment j (inner loop counter)

	/*Check if j < (size / 2 + size % 2)*/
	movl	%r13d, %eax       		// Load (size % 2) into %eax
	addl %r9d, %eax					//Add  (size / 2) to (size % 2)
	cmpl	%eax, -8(%rbp)          // Compare j with (size / 2 + size % 2)
	jl	.LtransposePixels           // If j < (size / 2 + size % 2), continue the inner loop

	addl	$1, -4(%rbp)          // Increment i (outer loop counter)

	/*Check if i < (size / 2 + size % 2)*/
	cmpl	%eax, -4(%rbp)        // Compare i with (size / 2 + size % 2)
	jl	.LtransposeRowLoop        // If i < (size / 2 + size % 2), continue the outer loop

	/*End of transpose function*/
	/*Move on to reflecting the quadrants*/
	movl	$0, -4(%rbp)        		 // Reset row iteration variable (i = 0)
	jmp	.LhorizReflectionColumnReset     // Jump to the outer loop

.LhorizReflectionColumnReset:
	movl	$0, -8(%rbp)         // Reset column iteration variable (j = 0)
	jmp	.LhorizReflectionLoop    // Jump to the inner loop

.LhorizReflectionLoop:
	/*Mirror the left side to the right side*/
	movq	IMAGE_DATA_OFFSET(%r15), %rdx         // Load the pointer to output image data

	/*Calculate the index with the given row and column*/
	movl	-4(%rbp), %eax       	// Load i into %eax
	imull	%r8d, %eax      		// Multiply i by size (i * size)
	movl	%eax, %ecx            	// Save the result in %ecx
	movl	-8(%rbp), %eax       	// Load j into %eax
	addl	%eax, %ecx            	// Calculate (i * size + j)
	movl	%r13d, %eax       		// Load (size % 2) into %eax
	addl	%ecx, %eax            	// Calculate (i * size + j + size % 2)
	/*Access output image pixel location*/
	cltq                       		// Sign extend %eax to %rax
	salq	$2, %rax              	// Multiply by 4 (sizeof(int))
	leaq	(%rdx,%rax), %rcx    	// Calculate the address of the original pixel
	movq	%r15, %rax				// Load the output image pointer into %rax

	/*Calculate new index for the reflection*/
	movl	-4(%rbp), %eax       	// Load i into %eax
	imull	%r8d, %eax      		// Multiply i by size (i * size)
	movl	%eax, %esi           	// Save the result in %esi
	movl	%r8d, %eax      	 	// Load size into %eax
	subl	$1, %eax             	// Calculate (size - 1)
	subl	-8(%rbp), %eax       	// Calculate (size - 1 - j)
	addl	%esi, %eax            	// Calculate (i * size + (size - 1 - j))

	/*Access the new index for the reflection and store the value*/
	cltq                        // Sign extend %eax to %rax
	salq	$2, %rax            // Multiply by 4 (sizeof(int))
	addq	%rax, %rdx          // Calculate the address of the destination pixel
	movl	(%rcx), %eax        // Load the original pixel
	movl	%eax, (%rdx)        // Store the original pixel in the new index
	addl	$1, -8(%rbp)        // Increment j (inner loop counter)

	/* Check if j < (size / 2)*/
	cmpl	%r9d, -8(%rbp)       		// Compare i with (size / 2)
	jl	.LhorizReflectionLoop           // If j < (size / 2), continue the inner loop

	addl	$1, -4(%rbp)         // Increment i (outer loop counter)

	/*Check if i < (size / 2 + size % 2)*/
	movl	%r13d, %eax       		// Load (size % 2) into %eax
	addl %r9d, %eax					//Add  (size / 2) to (size % 2)
	cmpl	%eax, -4(%rbp)       		// Compare i with (size / 2 + size % 2)
	jl	.LhorizReflectionColumnReset   	// If i < (size / 2 + size % 2), continue the outer loop

	movl	$0, -4(%rbp)        		 // Reset row iteration variable (i = 0)
	jmp	.LvertReflectionColumnReset      // Jump to the fifth loop (Loop5)

.LvertReflectionColumnReset:
	movl	$0, -8(%rbp)         			// Reset column iteration variable (j = 0)
	jmp	.LvertReflectionLoop                // Jump to the sixth loop (Loop6)

.LvertReflectionLoop:
	/*Reflect the top half of the image to the bottom half*/
	/*Calculate the original index with the given row and column*/
	movq	IMAGE_DATA_OFFSET(%r15), %rax       // Load the pointer to the output image data
	movl	-4(%rbp), %ecx       				// Load i into %ecx
	movl	%r13d, %edx       					// Load (size % 2) into %edx
	addl	%ecx, %edx           				// Calculate (i + size % 2)
	movl	%edx, %ecx            				// Save the result in %ecx
	imull	%r8d, %ecx     						// Multiply by size ((i + size % 2) * size)
	movl	-8(%rbp), %edx       				// Load j into %edx
	addl	%ecx, %edx           				// Calculate ((i + size % 2) * size + j)

	/*Access the output image pixel location*/
	movslq	%edx, %rdx            // Sign extend %edx to %rdx
	salq	$2, %rdx              // Multiply by 4 (sizeof(int))
	leaq	(%rax,%rdx), %rcx     // Calculate the address of original pixel

	/*Calculate the new index for the reflection*/
	movq	IMAGE_DATA_OFFSET(%r15), %rdx     // Load the pointer to output image data
	movl	%r8d, %eax       				// Load size into %eax
	subl	$1, %eax            		  // Calculate (size - 1)
	subl	-4(%rbp), %eax      		 // Calculate (size - 1 - i)
	imull	%r8d, %eax     			 	// Multiply by size ((size - 1 - i) * size)
	movl	%eax, %esi          	  // Save the result in %esi
	movl	-8(%rbp), %eax      	 // Load j into %eax
	addl	%esi, %eax           	 // Calculate ((size - 1 - i) * size + j)

	/*Access the new index for the reflection and store the value*/
	cltq                        	 // Sign extend %eax to %rax
	salq	$2, %rax             	 // Multiply by 4 (sizeof(int))
	addq	%rax, %rdx           	 // Calculate the address of the new pixel
	movl	(%rcx), %eax         	 // Load the original pixel
	movl	%eax, (%rdx)          	 // Store the original pixel in the new index
	addl	$1, -8(%rbp)         	 // Increment j (inner loop counter)

	/*Check if n < size*/
	cmpl	%r8d, -8(%rbp)      // Compare j with size
	jl	.LvertReflectionLoop    // If j < size, continue the inner loop

	addl	$1, -4(%rbp)         // Increment i (outer loop counter)

	/*Check if m < (size / 2)*/
	cmpl	%r9d, -4(%rbp)      			 // Compare i with (size / 2)
	jl	.LvertReflectionColumnReset          // If i < (size / 2), continue the outer loop

	movl	$1, %eax              // Return 1 (success)
	jmp	.kaleidoscopeFinished     // Jump to the end

.LnotSquareImage:
	movl	$0, %eax              // Return 0 (failure)

.kaleidoscopeFinished:
	movq %rbp, %rsp             // Restore the stack pointer
	popq	%rbp                 // Restore the base pointer
	ret                         // Return from the function

	/* This avoids linker warning about executable stack */
.section .note.GNU-stack,"",@progbits

/*
vim:ft=gas:
*/
