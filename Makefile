# Makefile for DEM-OpenMP-Solver
# Builds serial/parallel DEM solvers and validation tests

FC       = gfortran
FFLAGS   = -O2
OMPFLAGS = -fopenmp
PYTHON   = python

.PHONY: all compile_serial compile_parallel compile_tests \
        run_tests run_serial run_parallel plots clean

# ── Default ────────────────────────────────────────────────────────────────────
all: compile_serial compile_parallel compile_tests

# ── Compilation ────────────────────────────────────────────────────────────────
compile_serial:
	$(FC) $(FFLAGS) Serial/3d_dem.f90 -o Serial/dem_serial

compile_parallel:
	$(FC) $(FFLAGS) $(OMPFLAGS) Parallel/3d_dem_parallel.f90 -o Parallel/dem_parallel

compile_tests:
	$(FC) $(FFLAGS) Tests/test1_freefall.f90 -o Tests/test1_freefall
	$(FC) $(FFLAGS) Tests/test2_constvel.f90  -o Tests/test2_constvel
	$(FC) $(FFLAGS) Tests/test3_bounce.f90    -o Tests/test3_bounce

# ── Run ────────────────────────────────────────────────────────────────────────
run_tests: compile_tests
	@echo "--- Test 1: Free fall ---"
	cd Tests && ./test1_freefall
	@echo "--- Test 2: Constant velocity ---"
	cd Tests && ./test2_constvel
	@echo "--- Test 3: Bounce ---"
	cd Tests && ./test3_bounce

run_serial: compile_serial
	@echo "--- Running serial DEM solver ---"
	cd Serial && ./dem_serial

run_parallel: compile_parallel
	@echo "--- Running parallel DEM solver ---"
	cd Parallel && ./dem_parallel

# ── Plots ──────────────────────────────────────────────────────────────────────
plots:
	@echo "--- Generating plots ---"
	cd Plots && $(PYTHON) plot_ke_comparison.py
	cd Plots && $(PYTHON) plot_opt_comparison.py
	cd Plots && $(PYTHON) plot_scaling.py
	cd Plots && $(PYTHON) plot_test1.py
	cd Plots && $(PYTHON) plot_test2.py
	cd Plots && $(PYTHON) plots_test3.py

# ── Clean ──────────────────────────────────────────────────────────────────────
clean:
	rm -f Serial/dem_serial Serial/*.txt
	rm -f Parallel/dem_parallel Parallel/*.txt
	rm -f Tests/test1_freefall Tests/test2_constvel Tests/test3_bounce
	rm -f Tests/*.dat Tests/*.txt
