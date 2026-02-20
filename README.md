# Rehabilitation_Engineering

This repository contains the codes and the final report related to the group project developed for the "**Bioingegneria della Riabilitazione**" course (AY 2025/2026).

### 🎯 Aim of the project

The aim of this project was to develop and validate a **K-Nearest Neighbors (KNN) classifier** for the recognition of **wrist and finger movements** using High-Density Surface Electromyography (**HD-sEMG**).

The final report details the pipeline. The project involved processing signals from a 112-channel electrode grid wrapped around the forearm. The pipeline included the extraction of **Time-Domain (TD) features** (such as Root Mean Square and Waveform Length) and the implementation of a classification algorithm to distinguish between different motor tasks (Rest, Wrist Extension, Wrist Flexion, etc.). The project specifically focused on evaluating how the number of neighbors ($k$) and the choice of features impact the overall accuracy and the F1-score of the prosthetic control system.

### 💻 Technologies

**Data Acquisition**: **HD-sEMG system** with a 112-channel electrode sleeve (made by a 8x8 and a 8x6 matrix), sampling frequency of 2048 Hz.

**Signal Processing & Machine Learning**:
* **Software**: **MATLAB** (R2025a)
* **Pre-processing**: Bandpass filtering (20-400 Hz), Notch filter (50 Hz), and signal rectification.
* **Feature Extraction**: Time-Domain parameters (MAV, WL, SSC).
* **Classification**: **K-Nearest Neighbors (KNN)** with cityblock distance, 8 neighbors and 5-fold Cross-Validation.

**Experimental Setup**: Analysis performed on 12 specific hand/wrist motor tasks to simulate myoelectric prosthetic control.
