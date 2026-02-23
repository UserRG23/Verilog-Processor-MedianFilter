.text
    j main    

floor_log:
	addi t4, zero, 23
    srl t1, t1, t4
    addi t5, zero, 127
    sub t1, t1, t5
    
    addi a0, t1, 0
	ret
    

main:
    addi t0, zero, 0x00000008            
    lw a2, 0(t0)                       
    addi t0, zero, 0x00000004              
    lw a1, 0(t0)                        
	addi t6, zero, 0x0000000c              
	
	addi t3, zero, 0

for:
    beq t3, a1, done                       

    lw t1, 0(a2)
    jal floor_log
    sw a0, 0(a2)                        
    addi a2, a2, 0x4                                            
    addi t3, t3, 0x1                     
    j for 
    
done:
	j done

