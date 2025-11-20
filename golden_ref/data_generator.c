/**
 * Function - Generates test data for the 4x4 Systolic Array.
 *
 * This program creates three files required by the testbench:
 * 1. mem_a.hex: Q15 format data for A1 (4x4), A2 (8x4), and A3 (16x4), concatenated in order.
 * 2. mem_b.hex: Q15 format data for B1 (4x4), B2 (4x8), and B3 (4x16), concatenated in order.
 * 3. mem_i.hex: Instructions [4, 8, 16, 0].
 *
 * Q15 format (16-bit signed).
 * - 1 sign bit
 * - 15 fractional bits
 * - Range: [-1.0, 0.999969482421875]
 */

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>

typedef int16_t fixed_t;
#define Q_FACTOR 32767.0f

/**
 * Converts float to fixed point num
 * @param val - fp value
 * @return Q15 data
 */

fixed_t float_to_fixed(float val) {
    if (val >= 1.0f){
        val = 0.999969482421875f;
    }
    
    if (val < -1.0f){
        val = -1.0f;
    }
    return (fixed_t)(val * Q_FACTOR);
}

/**
 * Function - generate fixed_point data from rand fp data
 * @param - rows, cols
 * @return - kind of write to the file but not return anything
 */
void write_matrix_data(FILE *f, int rows, int cols) {

    printf("\t\tWriting %dx%d matrix\n", rows, cols);

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {

            float rand_float = ((float)rand() / (RAND_MAX / 2.0f)) - 1.0f;         
            fixed_t fixed_val = float_to_fixed(rand_float);
            fprintf(f, "%04X ", (uint16_t)fixed_val); 
        }
        fprintf(f, "\n");
    }
    fprintf(f, "\n");
}

/**
 * Function -  Generates A_Data (hex format)
 * @param - output filename
 */
void generate_mem_a(const char* filename) {
    FILE *f = fopen(filename, "w");
    if (f == NULL) {
        perror("Error opening file for mem_a");
        exit(1);
    }
    
    printf("Generating %s...\n", filename);
    // A1: 4x4
    // write_matrix_data(f, 4, 4);
    // A2: 8x4
    write_matrix_data(f, 8, 4);
    // A3: 16x4
    // write_matrix_data(f, 16, 4);
    
    fclose(f);
    printf("Successfully generated %s.\n\n", filename);
}

/**
 * Function - Generates B_Data (hex format)
 * @param - output filename
 */
void generate_mem_b(const char* filename) {
    FILE *f = fopen(filename, "w");
    if (f == NULL) {
        perror("Error opening file for mem_b");
        exit(1);
    }

    printf("Generating %s...\n", filename);
    // B1: 4x4
    // write_matrix_data(f, 4, 4);
    // B2: 4x8
    write_matrix_data(f, 4, 8);
    // B3: 4x16
    // write_matrix_data(f, 4, 16);
    
    fclose(f);
    printf("Successfully generated %s.\n\n", filename);
}

int main() {

    srand(time(NULL));

    printf("Starting test data generation...\n");

    generate_mem_a("mem_a.hex");
    generate_mem_b("mem_b.hex");

    printf("All data files generated successfully!\n");
    return 0;
}