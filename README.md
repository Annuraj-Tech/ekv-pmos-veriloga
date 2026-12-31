# EKV (sEKV) pMOS MOSFET Model — Verilog-A

A compact **Verilog-A** implementation of the **simplified EKV (sEKV)** **pMOS** MOSFET model for analog integrated circuit design, designed to compile with **OpenVAF** (`.osdi`) and simulate in **Ngspice** (v44.2+).

The model provides continuous expressions across **weak, moderate, and strong inversion** (assuming saturation), adapting the sEKV formulation to pMOS operation via `TYPE = -1.0` polarity inversion and P-type channel-length scaling parameters. It includes temperature scaling, intrinsic/overlap capacitances, node charges, transconductances, velocity saturation voltage, thermal and flicker noise, and operating-point (`OPP`) reporting.

> **Source & Attribution**
> Extracted and adapted from **Section 4.6 & Appendix A (`simple_model6`, pp. 73–74, 118–131)** of the thesis:
> *Alba Gallego Velázquez*, **"Verilog-A Based Implementation of a MOSFET Model for Analog Integrated Circuit Design"**, Grado en Ingeniería Electrónica Industrial y Automática, **Universidad de Valladolid** / **Technical University of Crete** (Chania, Crete), defended July 1, 2025.
> **Tutor:** Prof. Matthias Bucher · **UVA Exchange Supervisor:** Prof. Daniel Moriñigo Sotelo.
>
> Companion nMOS repository: [`Annuraj-Tech/ekv-nmos-veriloga`](https://github.com/Annuraj-Tech/ekv-nmos-veriloga)

---

## Repository Structure

```text
ekv-pmos-veriloga/
├── ekv_pmos.va                          # Standalone pMOS sEKV Verilog-A model (TYPE = -1.0)
├── testbench/
│   └── pmos_tb.sp                       # Example Ngspice DC sweep & OP testbench
├── reference/
│   └── simple_model6_appendix_a.va      # Verbatim transcription of thesis Appendix A
├── .gitignore
└── README.md
```

---

## How pMOS Operation Works (`TYPE = -1.0`)

Following Section 4.6 of the thesis, the same core EKV equations are reused for pMOS by inverting terminal voltages at the entry of the `analog` block and inverting branch currents at the output:

$$V_G = \text{TYPE} \cdot V_{GB}, \quad V_D = \text{TYPE} \cdot V_{DB}, \quad V_S = \text{TYPE} \cdot V_{SB} \qquad (\text{TYPE} = -1.0)$$

$$I_{DS} \leftarrow \text{TYPE} \cdot I_{DS}, \qquad I_{GD} \leftarrow \text{TYPE} \cdot \frac{dQ_{GD}}{dt}, \qquad I_{GS} \leftarrow \text{TYPE} \cdot \frac{dQ_{GS}}{dt}$$

All internal quantities (`VTO_L`, `Vp`, `qs`, `IC`, `Ids`, `Gm`, `Gms`, `Gds`) therefore remain positive magnitudes inside the model while presenting standard pMOS polarity at the external `(drain, gate, source, bulk)` terminals.

---

## Model Overview & Equations

### 1. P-type Channel-Length Scaling (extracted at $T = 27\,^\circ\text{C}$ / $300\,\text{K}$)

$$V_{T0,L} = V_{T0,a}\left(\frac{L}{L_{V_{T0}}}\right)^{V_{T0,b}} + V_{T0,c}, \qquad n_L = n_a\left(\frac{L}{L_{n_0}}\right)^{n_b} + n_c$$

$$I_{0,L} = I_{0,a}\left(\frac{L}{L_{I_0}}\right)^{I_{0,b}} + I_{0,c}, \qquad \lambda_c = \frac{L_{\text{sat}}}{L} + \lambda_{c0}$$

### 2. Temperature Scaling & Pinch-off Voltage

$$U_t = \frac{kT}{q}, \qquad V_{T0}(T) = V_{T0,L} - \text{TCV}\,(T - T_{\text{nom}})$$

$$n(T) = n_L\left(\frac{T}{T_{\text{nom}}}\right)^{\text{NEX}}, \qquad KP(T) = KP\left(\frac{T}{T_{\text{nom}}}\right)^{\text{BEX}}, \qquad \mu_0 = \frac{KP(T)}{C_{OX}}$$

$$V_p = \frac{V_G - V_{T0}(T)}{n(T)}$$

### 3. Normalized Source Inversion Charge & Inversion Coefficient
Solved using an analytical **LambertW** approximation of:

$$\frac{V_p - V_S}{U_t} = 2q_s + \ln(q_s)$$

$$IC = \frac{4(q_s^2 + q_s)}{2 + \lambda_c + \sqrt{4(1 + \lambda_c) + \lambda_c^2(1 + 2q_s)^2}}$$

### 4. Drain Current (Saturation)

$$I_{\text{spec}\square} = 2\,n\,\mu_0\,C_{OX}\,U_t^2, \qquad I_{\text{spec}} = I_{\text{spec}\square}\,\frac{W}{L}, \qquad I_{DS} = I_{\text{spec}} \cdot IC$$

### 5. Capacitances & Intrinsic Node Charges

$$C_{gd} = C_{OX}\,W\,L_{OV}, \qquad C_{gs} = C_{OX}\,W\left[L\,\frac{q_s}{3}\,\frac{2q_s + 3}{(q_s + 1)^2} + L_{OV}\right]$$

In saturation ($q_d \ll q_s$):

$$q_S = \frac{n}{3}\left(2q_s + \frac{(1 + 0.8q_s)q_s^2}{2(q_s + 1)^2}\right), \qquad q_D = \frac{n}{3}\left(q_s + \frac{(1 + 1.2q_s)q_s^2}{2(q_s + 1)^2}\right)$$

### 6. Velocity Saturation Voltage & Transconductances

$$V_{DS,\text{sat}} = 2U_t\left(\sqrt{IC + \tfrac{1}{4}} + \tfrac{3}{2}\right)$$

$$g_{ms} = \frac{\sqrt{(\lambda_c IC + 1)^2 + 4IC} - 1}{\lambda_c(\lambda_c IC + 1) + 2}, \qquad G_{ms} = \frac{g_{ms}\,I_{\text{spec}}}{U_t}$$

$$g_{ds} = \frac{\sigma_d}{n}\,g_{ms}\Big|_{\lambda_d = \lambda_c}, \qquad G_m = \frac{G_{ms}}{n}$$

### 7. Noise Models
- **Thermal noise:** $S_{\Delta I_D}^{(\text{th})} = 4kT\,\gamma_{\text{noise}}\,G_{ms}$, with $\gamma_{\text{noise}} = \frac{2}{3}\frac{q_s + 3/4}{q_s + 1}$
- **Flicker noise:** $S_{\Delta I_D}^{(\text{fl})}(f) = \dfrac{G_m^2 K_F}{W \cdot L \cdot C_{GOX} \cdot f^{AF}}$ (see *Implementation Notes* below regarding `CGOX` vs. `COX`)

---

## Default pMOS Parameters

### Basic, Temperature, Capacitance, Transconductance & Noise

| Parameter | Default | Description | Units |
| :--- | :--- | :--- | :--- |
| `L` | `0.5e-6` | Drawn channel length | m |
| `W` | `0.5e-6` | Drawn channel width | m |
| `VTO` | `0.5` | Nominal long-channel threshold voltage magnitude | V |
| `k` | `1.3807e-23` | Boltzmann constant | J/K |
| `q` | `1.602e-19` | Elementary charge | C |
| `COX` | `10.0e-3` | Gate oxide capacitance per unit area | F/m² |
| `KP` | `500.0e-6` | $\mu_0 \cdot C_{OX}$ at nominal temperature | A/V² |
| `EOX` | `3.45e-11` | Oxide permittivity | F/m |
| `SCALE` | `1.0` | Geometry scale factor | — |
| `TYPE` | `-1.0` | Device polarity (`-1.0` for pMOS) | — |
| `DL`, `DW`, `XL`, `XW` | `0.0` | Length/width & optical offsets | m |
| `TEMP` | `37.0` | Device operating temperature | °C |
| `TNOM` | `25.0` | Nominal reference temperature | °C |
| `TCV` | `1.0e-3` | Threshold voltage temperature coefficient | V/K |
| `NO_TNOM` | `1.0` | Slope factor fine-tuning parameter at `TNOM` | — |
| `NEX` | `0.12` | Slope factor temperature exponent | — |
| `BEX` | `-1.5` | `KP` temperature exponent | — |
| `LOV` | `10.0e-9` | Gate-source / gate-drain overlap length | m |
| `SIGMA_D` | `0.6` | Body-effect / DIBL output conductance coeff | — |
| `AF` | `1.0` | Flicker noise exponent | — |
| `KF` | `1.0e-25` | Flicker noise coefficient | — |

### pMOS Length-Scaling Parameters (Thesis Table 4.9)

| Parameter | Value | Description | Units |
| :--- | :--- | :--- | :--- |
| `LAMBDA_C0_P` | `0.15` | Minimal velocity saturation parameter | — |
| `LSAT_P` | `19.2e-9` | Channel saturation length | m |
| `VTO_A_P` | `0.06` | Threshold voltage scaling coeff `a` | V |
| `VTO_B_P` | `-0.405` | Threshold voltage scaling exponent `b` | — |
| `VTO_C_P` | `0.339` | Threshold voltage scaling offset `c` | V |
| `N_A_P` | `1.985` | Slope factor scaling coeff `a` | — |
| `N_B_P` | `-2.9` | Slope factor scaling exponent `b` | — |
| `N_C_P` | `1.2382` | Slope factor scaling offset `c` | — |
| `IO_A_P` | `-0.31e-7` | Specific current/sq scaling coeff `a` (see notes) | A |
| `IO_B_P` | `-1.8525` | Specific current/sq scaling exponent `b` | — |
| `IO_C_P` | `2.24e-7` | Specific current/sq scaling offset `c` | A |
| `L_VTO_P` | `10.0e-6` | Reference length for `VTO` scaling | m |
| `L_NO_P` | `4.15e-8` | Reference length for `N` scaling | m |
| `L_IO_P` | `0.187e-6` | Reference length for `I0` scaling | m |

### Computed Length-Scaling Check

| $L$ | $V_{T0,L}$ (V) | $n_L$ (—) | $I_{0,L}$ (A) | $\lambda_c$ (—) |
| :--- | :--- | :--- | :--- | :--- |
| `0.13 µm` | `0.6873` | `1.3106` | `1.6320e-7` | `0.2977` |
| `1.00 µm` | `0.4915` | `1.2384` | `2.2261e-7` | `0.1692` |
| `10.00 µm` | `0.3990` | `1.2382` | `2.2398e-7` | `0.1519` |

---

## Operating Point Parameters (`OPP`)

The model exports 23 operating-point parameters accessible in Ngspice via `@<instance>[<name>]`:
`Id_op`, `IC_op`, `qs_op`, `Cgs_op`, `Cgd_op`, `cgs_op`, `cgd_op`, `Gm_op`, `Gms_op`, `Gds_op`, `gm_op`, `gms_op`, `gds_op`, `Gm_Id_op`, `Gms_Id_op`, `Gds_Id_op`, `GmUt_Id_op`, `GmsUt_Id_op`, `GdsUt_Id_op`, `I_flicker_noise_op`, `V_flicker_noise_op`, `I_thermal_noise_op`, `V_thermal_noise_op`.

---

## Compilation & Simulation (OpenVAF + Ngspice)

```bash
# 1. Compile Verilog-A model to OSDI shared library
openvaf ekv_pmos.va

# 2. Run the example Ngspice testbench
ngspice testbench/pmos_tb.sp
```

---

## Implementation Notes (Differences vs. Thesis Appendix A)

The verbatim Appendix A transcription is preserved in [`reference/simple_model6_appendix_a.va`](reference/simple_model6_appendix_a.va). The standalone [`ekv_pmos.va`](ekv_pmos.va) applies the following cleanup/fixes for standard Verilog-A & OpenVAF compatibility:

1. **ASCII Backticks:** Replaced PDF typographic quotes (`‘`) with standard Verilog-A backticks (`` ` ``).
2. **Removed Duplicate `nature`/`discipline` Definitions:** Relies on `` `include "disciplines.vams" `` directly to avoid redeclaration errors in OpenVAF.
3. **Floating-Point Division in Thermal Noise:** Changed `(3/4)` and `(2/3)` to `(3.0/4.0)` and `(2.0/3.0)` so integer division does not evaluate to `0`.
4. **Standard Noise Contributions:** Replaced assignment of `flicker_noise(...)` to a `real` variable and direct PSD addition with standard Verilog-A `white_noise(I_thermal_noise, "thermal") + flicker_noise(S_flicker, AF, "flicker")` inside the branch contribution, while exposing the analytical 1 Hz PSD coefficient via `I_flicker_noise_op` / `V_flicker_noise_op`.
5. **Known Thesis Notes:**
   - **Unit comments** in `ekv_pmos.va` are corrected (`COX` in `F/m²`, `CGOX`/`Cgs`/`Cgd` in `F`, `KP` in `A/V²`, `tox` in `m`).
   - **`IO_A_P` sign:** Table 4.9 and Appendix A list `-0.31E-7`, whereas Fig. 5.2 (both model plot and reference [16] annotation `a = 3.1505E-08`) uses a positive coefficient. This repository keeps `-0.31E-7` from Appendix A; update to `+0.31E-7` if matching Fig. 5.2 directly.
   - **`L_VTO_P` value:** Table 4.9 and Appendix A list `10.0E-6`, whereas the Fig. 5.2 right-hand reference annotation [16] prints `L_VTO = 1E-07`. This repository preserves `10.0E-6` from Appendix A.
   - **`KP` / temperature scaling:** As noted in thesis Section 5.2, the thesis uses the same `KP`, `TCV`, `NEX`, and `BEX` defaults for both nMOS and pMOS (in physical CMOS, hole mobility is lower than electron mobility — adjust `KP` when calibrating to a specific PDK).
   - **`Gm` formula:** Thesis Eq. (4.49) writes $G_m = n G_{ms}$, whereas Appendix A correctly implements $G_m = G_{ms}/n$.
   - **Flicker noise denominator:** Appendix A writes `(KF * Gm * Gm) / (W * L * CGOX)`, where `CGOX = W * L * COX` (Eq. 4.56 uses `COX` per unit area). Kept as in Appendix A for fidelity; verify before quantitative noise extraction.
   - **Local compiler check:** `openvaf` was not available when this repository was created, so OSDI compilation should be verified in your local OpenVAF / WSL environment.

---

## References

1. C. Enz, F. Chicco, and A. Pezzotta, *"Nanoscale MOSFET Modeling: Part 1: The Simplified EKV Model for the Design of Low-Power Analog Circuits,"* IEEE Solid-State Circuits Mag., vol. 9, no. 3, pp. 26–35, 2017.
2. M. Bucher et al., *"The EPFL-EKV MOSFET Model Equations for Simulation,"* Version 2.6, 1998.
3. A. Bazigos et al., *"MOSFET Compact Model Model's Documentation (EKV3),"* 2011.
4. N. Makris and M. Bucher, *"Temperature scaling of CMOS analog design parameters,"* IEEE MELECON, 2012.
5. G. Vitsios, *"Determination of Parameters for the MOSFET Model for Analog CMOS Circuit Design Complete Circuit Simulation with Open Access,"* Technical University of Crete, 2024.
6. D. G. A. Neto, C. M. Adornes, and G. Maranhao, *"ACM NMOS model (Verilog-A),"* 2023.
