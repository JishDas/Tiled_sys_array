#include<stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <string.h>

typedef int16_t fixed_t;

typedef struct{
    fixed_t* arr;
    uint8_t num_row;
    uint8_t num_col;
}FixedArr;

int16_t satSum(int32_t op){

    const int32_t max_q30 = (int32_t)INT16_MAX << 15;
    const int32_t min_q30 = (int32_t)INT16_MIN << 15;

    int32_t temp_rounded;

    temp_rounded = op + (1 << 14);
    if (temp_rounded > max_q30) {
        return INT16_MAX; // Clamp to max Q1.15
    }

    if (temp_rounded < min_q30) {
        return INT16_MIN; // Clamp to min Q1.15
    }

    return (int16_t)(temp_rounded >> 15);
}

void fixed_point_matmul(FixedArr* arrA, FixedArr* arrB, FixedArr* arrC)
{
    // C(n1*n2) = A(n1*m1)*B(m1*n2)

    uint8_t n1 = arrA->num_row;
    uint8_t m1 = arrA->num_col;
    uint8_t n2 = arrB->num_col;

    int32_t temp_sum, tempA, tempB;

    for(uint8_t i = 0; i < n1; i++){
        for(uint8_t j = 0; j < n2; j++){
            temp_sum = 0;
            for(uint8_t k = 0; k < m1; k++){
                tempA = (int32_t)arrA->arr[i*m1+k];    // Q2.30 format
                tempB = (int32_t)arrB->arr[k*n2+j];
                temp_sum+= tempA*tempB;
                // temp_sum = (int32_t)satSum(temp_sum + tempA*tempB);
            }
            arrC->arr[i*n2+j] = satSum(temp_sum);
        }
    }
}

void read_arr(FixedArr* arr, const char* filename, int num_rd){

    FILE *f = fopen(filename, "r");
    if (f == NULL) {
        perror("Error opening file for reading");
        exit(1);
    }
    
    arr->arr = (fixed_t*)malloc(num_rd * sizeof(fixed_t));
    if (arr->arr == NULL) {
        perror("Memory allocation failed");
        fclose(f);
        exit(1);
    }
    
    for(int i = 0; i < num_rd; i++){
        if(fscanf(f, "%hx", &arr->arr[i]) != 1){
            perror("Error reading data from file");
            fclose(f);
            free(arr->arr);
            exit(1);
        }
    }
    
    fclose(f);
}

void write_arr(FixedArr* arr, const char* filename){

   FILE *f = fopen(filename, "w");
    if (f == NULL) {
        perror("Error opening file for writing");
        exit(1);
    }
    for(int i = 0; i < arr->num_row; i++){
        for(int j = 0; j < arr->num_col; j++){
            fprintf(f, "%04X ", (uint16_t)arr->arr[i*arr->num_col+j]);
        }
        fprintf(f, "\n");
    }
    fprintf(f, "\n");
    fclose(f);
}

void operate_arr(FixedArr* A, FixedArr* B, FixedArr* C, int dim1, int dim2, int dim3, int opid){

    printf("Starting with %dst operation : %dx%d * %dx%d matmul\n", opid, dim1, dim2, dim2, dim3);
    int num_elementA = dim1*dim2;
    int num_elementB = dim2*dim3;
    
    A->num_row = dim1;
    A->num_col = dim2;
    B->num_row = dim2;
    B->num_col = dim3;
    C->num_row = dim1;
    C->num_col = dim3;
    C->arr = (fixed_t*)calloc(dim1*dim3, sizeof(fixed_t));
    
    // printf("Reading arr A\n");
    read_arr(A, "mem_a.hex", dim1*dim2);
    // printf("Reading arr B\n");
    read_arr(B, "mem_b.hex", dim2*dim3);
    // printf("Doing matmul\n");
    fixed_point_matmul(A, B, C);
    // printf("Writing to arr C\n");
    write_arr(C, "ref_matmul.hex");

    free(A->arr);
    free(B->arr);
    free(C->arr);

    printf("Finished with curr operation\n");

}

int main(){
    FixedArr *A = (FixedArr*)malloc(sizeof(FixedArr));
    FixedArr *B = (FixedArr*)malloc(sizeof(FixedArr));
    FixedArr *C = (FixedArr*)malloc(sizeof(FixedArr));

    if (A == NULL || B == NULL || C == NULL) {
        perror("Memory allocation failed for structs");
        exit(1);
    }

    // if(remove("ref_matmul.hex")){
    //     return 1;
    // }

    // 1st op -> 4x4 * 4x4
    operate_arr(A, B, C, 4, 4, 4, 1);

    // 2nd op -> 8x4 * 4x8
    // operate_arr(A, B, C, 8, 4, 8, 2);

    // 3rd op -> 16x4 * 4x16
    // operate_arr(A, B, C, 16, 4, 16, 3);

    free(A);
    free(B);
    free(C);
    
    return 0;
}