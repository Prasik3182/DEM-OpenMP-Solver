# DEM OpenMP Solver

A three-dimensional Discrete Element Method (DEM) solver 
implemented in Fortran for simulating spherical particles 
undergoing translational motion inside a rectangular box domain.

This project was developed as part of the HPSC 2026 course 
assignment on OpenMP parallelization of scientific computing codes.

## Overview

The solver computes particle-particle and particle-wall contact 
forces using a linear spring-dashpot model. The equations of 
motion are integrated using a semi-implicit Euler scheme. The 
computationally intensive particle-particle contact detection 
loop is parallelized using OpenMP, achieving a speedup of 
3.66x with 8 threads for N=1000 particles.

## Requirements

- gfortran (with OpenMP support)
- Python 3
- matplotlib
- numpy

## How to Build and Run

Build everything:
