* Ngspice testbench for the EKV (sEKV) pMOS Verilog-A model (ekv_pmos.va)
* Prerequisites:
*   1. Compile: openvaf ekv_pmos.va   -> generates ekv_pmos.osdi
*   2. Run:     ngspice pmos_tb.sp

.title sEKV pMOS Transfer Characteristic Testbench

.control
    pre_osdi ./ekv_pmos.osdi
.endc

* Model instantiation (L = 0.5 um, W = 0.5 um, T = 37 C, TYPE = -1.0)
.model pmos_ekv ekv_pmos L=0.5e-6 W=0.5e-6 TEMP=37.0 TYPE=-1.0

* Supply and gate sweep sources (bulk referenced at node 0)
Vd drain 0 DC -1.2
Vg gate  0 DC -0.7
Vs src   0 DC 0.0
Vb bulk  0 DC 0.0

* Device under test: drain gate source bulk
N1 drain gate src bulk pmos_ekv

* DC transfer sweep across weak, moderate, and strong inversion
.dc Vg -1.5 0 0.01

.control
    run
    set wr_vecnames
    set wr_singlescale

    * Print operating point check at Vg = -0.7 V
    op
    print @n1[Id_op] @n1[IC_op] @n1[qs_op] @n1[Cgs_op] @n1[Cgd_op]
    print @n1[Gm_op] @n1[Gms_op] @n1[Gds_op] @n1[GmUt_Id_op] @n1[GmsUt_Id_op]
    print @n1[I_thermal_noise_op] @n1[V_thermal_noise_op]

    * Export DC sweep data for MATLAB / Python plotting
    wrdata pmos_id_vg.txt i(Vd)
.endc

.end
