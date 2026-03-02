# ======== CONJUNTOS ========
set Nos;                                   # Todos os nos (deposito + clientes)
param Deposito symbolic in Nos;            # No deposito
set Clientes := Nos diff {Deposito};       # Apenas os clientes
# ======== PARAMETROS ========
param NumeroVeiculos integer > 0;          # p no artigo
param Custo    {Nos, Nos}     >= 0;        # Custo de percorrer arco (i,j)
param Demanda  {Clientes}     >= 0;        # Demanda de cada cliente
param Capacidade              > 0;         # Capacidade de cada veiculo

# ======== Calculo das Economias (Savings) ========
# s_ij = c_i0 + c_0j - c_ij
param Saving {i in Clientes, j in Clientes: i != j} :=
    Custo[i, Deposito] + Custo[Deposito, j] - Custo[i, j];

# ======== Auxiliar para ver o custo total no final ========
# Custo se todos os clientes fossem atendidos separadamente (constante)
param CustoTodosSeparados :=
    sum {i in Clientes} (Custo[i, Deposito] + Custo[Deposito, i]);

# ======== VARIAVEIS DE DECISAO ========
var x {i in Nos, j in Nos: i != j} binary;    # 1 se arco (i,j) e usado
var y {i in Clientes} >= 0;                   # carga apos visitar cliente i

# ======== FUNCAO OBJETIVO ========
# Maximizar a economia total
maximize TotalSaving:
    sum {i in Clientes, j in Clientes: i != j} Saving[i, j] * x[i, j];

# ======== RESTRICOES ========

# R1 - Exatamente 'p' veiculos saem do deposito
R1: sum {j in Clientes} x[Deposito, j] = NumeroVeiculos;

# R2 - Cada cliente e visitado exatamente uma vez 
R2 {j in Clientes}: sum {i in Nos: i != j} x[i, j] = 1;

# R3 - No maximo um arco sai de cada cliente
# (o ultimo cliente da rota nao tem saida explicita para outro cliente)
R3 {i in Clientes}:
    sum {j in Clientes: j != i} x[i, j] <= 1;

# R4 - Continuidade da rota e eliminacao de sub-tours 
R4 {i in Clientes, j in Clientes: i != j}:
    y[i] + Demanda[j] * x[i, j] - Capacidade * (1 - x[i, j]) <= y[j];

# R5 - Limites de carga acumulada
R5 {i in Clientes}:
    Demanda[i] <= y[i] <= Capacidade;

# Resumo dos resultados
solve;

printf "\n================ RESULTADOS ================\n";
printf "Economia total obtida:               %12.2f\n", TotalSaving;
printf "Custo de todos clientes separados:   %12.2f\n", CustoTodosSeparados;
printf "Custo total das rotas:     %12.2f\n",
        CustoTodosSeparados - TotalSaving;

printf "\nRotas (arcos ativos):\n";

printf "  Deposito -> Cliente (inicio de cada rota):\n";
for {j in Clientes: x[Deposito, j] > 0.5} {
    printf "    %s -> %s   custo: %.2f\n", Deposito, j, Custo[Deposito, j];
}

printf "  Cliente -> Cliente:\n";
for {i in Clientes, j in Clientes: i != j && x[i, j] > 0.5} {
    printf "    %s -> %s   custo: %.2f\n", i, j, Custo[i, j];
}

printf "  Cliente -> Deposito (fim de cada rota):\n";
for {i in Clientes: sum {j in Clientes: j != i} x[i, j] < 0.5
                 && sum {k in Nos:      k != i} x[k, i] > 0.5} {
    printf "    %s -> %s   custo: %.2f\n", i, Deposito, Custo[i, Deposito];
}

printf "\nCarga por rota:\n";
printf "  %-12s  %-14s  %-12s\n", "Fim da rota", "Carga total", "Carga ociosa";
printf "  ----------------------------------------\n";
for {i in Clientes: sum {j in Clientes: j != i} x[i, j] < 0.5
                 && sum {k in Nos:      k != i} x[k, i] > 0.5} {
    printf "  %-12s  %-14.2f  %-12.2f\n", i, y[i], Capacidade - y[i];
}

printf "===========================================\n";
end;
