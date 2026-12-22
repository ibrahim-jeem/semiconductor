
//input ports
add mapped point SYS_CLOCK SYS_CLOCK -type PI PI
add mapped point SRST SRST -type PI PI
add mapped point Ain[3] Ain[3] -type PI PI
add mapped point Ain[2] Ain[2] -type PI PI
add mapped point Ain[1] Ain[1] -type PI PI
add mapped point Ain[0] Ain[0] -type PI PI
add mapped point Bin[3] Bin[3] -type PI PI
add mapped point Bin[2] Bin[2] -type PI PI
add mapped point Bin[1] Bin[1] -type PI PI
add mapped point Bin[0] Bin[0] -type PI PI

//output ports
add mapped point Y[7] Y[7] -type PO PO
add mapped point Y[6] Y[6] -type PO PO
add mapped point Y[5] Y[5] -type PO PO
add mapped point Y[4] Y[4] -type PO PO
add mapped point Y[3] Y[3] -type PO PO
add mapped point Y[2] Y[2] -type PO PO
add mapped point Y[1] Y[1] -type PO PO
add mapped point Y[0] Y[0] -type PO PO

//inout ports




//Sequential Pins
add mapped point A[0]/q A_reg[0]/Q -type DFF DFF
add mapped point A[2]/q A_reg[2]/Q -type DFF DFF
add mapped point A[3]/q A_reg[3]/Q -type DFF DFF
add mapped point B[0]/q B_reg[0]/Q -type DFF DFF
add mapped point B[2]/q B_reg[2]/Q -type DFF DFF
add mapped point A[1]/q A_reg[1]/Q -type DFF DFF
add mapped point B[3]/q B_reg[3]/Q -type DFF DFF
add mapped point B[1]/q B_reg[1]/Q -type DFF DFF
add mapped point Y[6]/q Y_reg[6]/Q -type DFF DFF
add mapped point Y[1]/q Y_reg[1]/Q -type DFF DFF
add mapped point Y[0]/q Y_reg[0]/Q -type DFF DFF
add mapped point Y[7]/q Y_reg[7]/Q -type DFF DFF
add mapped point Y[4]/q Y_reg[4]/Q -type DFF DFF
add mapped point Y[3]/q Y_reg[3]/Q -type DFF DFF
add mapped point Y[2]/q Y_reg[2]/Q -type DFF DFF
add mapped point Y[5]/q Y_reg[5]/Q -type DFF DFF



//Black Boxes



//Empty Modules as Blackboxes
