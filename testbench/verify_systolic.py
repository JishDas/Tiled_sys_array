import os

def hex_to_q15(hex_str):
    """Converts 16-bit hex string (Q1.15) to float."""
    val = int(hex_str, 16)
    # Handle two's complement for negative numbers
    if val > 32767:
        val -= 65536
    return val / 32768.0

def load_mem_file(filename, rows, cols):
    """Reads a hex memory file into a 2D list of floats."""
    matrix = []
    if not os.path.exists(filename):
        print(f"Error: {filename} not found.")
        return [[0.0]*cols for _ in range(rows)]
    
    with open(filename, 'r') as f:
        # Read all tokens (words) from the file
        tokens = f.read().split()
        
    token_idx = 0
    for r in range(rows):
        row_data = []
        for c in range(cols):
            if token_idx < len(tokens):
                row_data.append(hex_to_q15(tokens[token_idx]))
                token_idx += 1
            else:
                row_data.append(0.0)
        matrix.append(row_data)
    return matrix

def mat_mul_4x4(A, B):
    """Computes C = A x B for 4x4 matrices."""
    C = [[0.0]*4 for _ in range(4)]
    for i in range(4):          # Row of A
        for j in range(4):      # Col of B
            acc = 0.0
            for k in range(4):  # Dot product sum
                # Note: Depending on how you stored data in mem_a/mem_b,
                # you might need to transpose one of these access patterns.
                # Standard assumption: mem_a is Row-Major, mem_b is Row-Major
                acc += A[i][k] * B[k][j]
            C[i][j] = acc
    return C

def print_matrix(name, matrix):
    print(f"--- {name} ---")
    for row in matrix:
        print("  " + " ".join(f"{val:7.4f}" for val in row))
    print()

# --- Main Execution ---
if __name__ == "__main__":
    # 1. Load Inputs (Assuming 4x4 relevant data blocks for checking)
    # Adjust '16' to however many columns you actually populated in the hex files
    print("Loading Hex Files...")
    mat_a = load_mem_file("../golden_ref/mem_a.hex", 16, 4) 
    mat_b = load_mem_file("../golden_ref/mem_b.hex", 4, 16)
    
    # 2. Load Simulation Output
    mat_c_sim = load_mem_file("memC.hex", 16, 16)

    # 3. Compute Expected Result (Python Gold Reference)
    # We use a standard Matrix Multiply here. If your systolic array 
    # implements a specific flow (like Output Stationary with A transposed),
    # you may need to swap indices in 'mat_mul_4x4'.
    mat_c_gold = load_mem_file("../golden_ref/ref_matmul.hex", 16, 16)

    # 4. Display Results
    print_matrix("Matrix A (Input)", mat_a)
    print_matrix("Matrix B (Input)", mat_b)
    print_matrix("Matrix C (Simulation Output)", mat_c_sim)
    print_matrix("Matrix C (Expected/Python)", mat_c_gold)

    # 5. Compare
    print("--- Verification ---")
    mismatch = False
    for i in range(4):
        for j in range(4):
            diff = abs(mat_c_sim[i][j] - mat_c_gold[i][j])
            # Tolerance for fixed-point precision loss
            if diff > 0.001: 
                print(f"MISMATCH at [{i}][{j}]: Sim={mat_c_sim[i][j]:.4f}, Gold={mat_c_gold[i][j]:.4f}")
                mismatch = True
    
    if not mismatch:
        print("SUCCESS: Simulation matches Python reference!")
    else:
        print("FAILURE: Mismatches detected (check transposes or timing).")