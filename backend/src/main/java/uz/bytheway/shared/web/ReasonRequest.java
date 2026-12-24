package uz.bytheway.shared.web;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Administratorning sababi yozilishi shart bo'lgan amali. */
public record ReasonRequest(@NotBlank @Size(max = 500) String reason) {}
