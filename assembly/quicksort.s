main:
    #Inicializando pilha no final da memoria_dados (1 KB).
    #A pilha cresce de forma descendente (de 1020 até 0), garantindo espaço seguro. 
    #Isso, para armazenar os contextos (endereços de retorno e variáveis) durante as chamadas recursivas.
    addi sp, x0, 1020

    #Gravando um vetor de teste [30, 15, 12, 0, -5, 7] na memória (endereços 0 até 20).
    #Isso, atribuindo o valor temporariamente para t0 e depois realizando o store na devida posição em memória.
    addi t0, x0, 30
    sw   t0, 0(x0)          #mem[0] = 30.
    addi t0, x0, 15
    sw   t0, 4(x0)          #mem[1] = 15.
    addi t0, x0, 12
    sw   t0, 8(x0)          #mem[2] = 12.
    #Utilizando o registrador x0 para remover a necessidade de atribuir 0 para t0.
    sw   x0, 12(x0)         #mem[3] = 0.
    addi t0, x0, -5
    sw   t0, 16(x0)         #mem[4] = -5.
    addi t0, x0, 7
    sw   t0, 20(x0)         #mem[5] = 7.

    #low  = endereço 0 (vetor[0]), atribuído a a0.
    addi a0, x0, 0

    #high = endereço 20 (vetor[5]), atribuído a a1.
    addi a1, x0, 20

    #Chamando quicksort(0, 20).
    jal  ra, quicksort

#Laço infinito ao terminar. Isso, para evitar que o processador continue lendo lixo depois do fim do programa.
fim:
    beq  x0, x0, fim

#Função quicksort que recebe de parâmetros o low (a0) e o high(a1).
quicksort:
    #Caso base: se low >= high, o vetor tem 0 ou 1 elemento (não dá para ordenar), então pulamos para o final.
    bge  a0, a1, quicksort_fim

    #Particionamento de Lomuto (definindo os valores do pivô e os iniciais de i e j).
    lw   t0, 0(a1)          #t0 = pivô = *high.
    addi t1, a0, -4         #i = low - 4 bytes.
    add  t2, a0, x0         #j = low.

loop:
    #Se j >= high, todos os valores (com exceção do pivô) já foram analisados.
    #Finalizando, assim, a varredura.
    bge  t2, a1, loop_fim
    #Atribuindo o valor indicado por j para o registrador t3 para eventuais comparações e trocas.
    lw   t3, 0(t2)
    #Se t3 >= pivô, não precisa jogar para a esquerda.
    bge  t3, t0, nao_troca
    #Avançando a fronteira dos menores (i += 4).
    addi t1, t1, 4
    #Usando o registrador t4 como auxiliar para realizar a troca entre os valores de i e j.
    lw   t4, 0(t1)  #t4 recebe o valor de i.
    sw   t3, 0(t1)  #Aplicando o valor de t3(j) no i.
    sw   t4, 0(t2)  #Aplicando t4(i antigo) no j.

#Se j for maior que o pivô, a troca entre i e j não acontece, vindo diretamente para essa seção.
nao_troca:
    #Fazendo com que o ponteiro j passe a apontar para o próximo valor do vetor (j += 4).
    addi t2, t2, 4
    #Retomando o início do loop por meio da instrução jal, até que o caso base seja atingido.
    jal  x0, loop

#Seção atingida quando o loop alcança o caso base, determinando a posição final do pivô e realizando as últimas trocas.
loop_fim:
    #i = i + 4 (posição definitiva do pivô).
    addi t1, t1, 4
    #Troca o valor de i com o do high (colocando pivô no lugar certo), novamente com ajuda do auxiliar t4.
    lw   t4, 0(t1)  #t4 recebe o valor de i.
    sw   t0, 0(t1)  #t1(1) recebe o valor de t0(pivô). 
    sw   t4, 0(a1)  #high(a1) recebe o valor de t4(antigo i).

    #Salvando o contexto na pilha antes das 2 chamadas recursivas.
    addi sp, sp, -12        #Reserva 3 palavras (12 bytes) na pilha.
    sw   ra, 8(sp)          #Salva endereço de retorno.
    sw   t1, 4(sp)          #Salva p (posição do pivô).
    sw   a1, 0(sp)          #Salva high.

    #1ª chamada: quicksort(low, i - 4).
    addi a1, t1, -4         #a0 já é 'low'; ajusta a1 = i - 4.
    jal  ra, quicksort

    #2ª chamada: quicksort(i + 4, high).
    lw   t1, 4(sp)          #Recupera i da pilha.
    addi a0, t1, 4          #a0 = i + 4.
    lw   a1, 0(sp)          #a1 = high original.
    jal  ra, quicksort

    #Restaurando o endereço de retorno.
    lw   ra, 8(sp)
    #Desfazendo a reserva na pilha.      
    addi sp, sp, 12

#Quando o caso base do quicksort é atingido.
quicksort_fim:
    #Retorna para quem chamou (ret).
    jalr x0, 0(ra)