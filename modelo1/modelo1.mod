# ======== CONJUNTOS ========
set Nos;                                   # Todos os nos (deposito + clientes)
param Deposito symbolic in Nos;            # No deposito
set Clientes := Nos diff {Deposito};       # Apenas os clientes
param NumeroVeiculos integer > 0;          # Conjunto de veiculos
set Veiculos := 1..NumeroVeiculos;
# ======== PARAMETROS ========
param n := card(Clientes);                 # Numero de clientes
param Custo    {Nos, Nos}     >= 0;        # Custo de percorrer arco (i,j)
param Demanda  {Clientes}     >= 0;        # Demanda de cada cliente
param Capacidade              > 0;         # Capacidade de cada veiculo
# ======== VARIAVEIS DE DECISAO ========
# x[r,i,j] = 1 se o veiculo r percorre o arco (i,j)
var x {r in Veiculos, i in Nos, j in Nos: i != j} binary;
# y[i,j] = quantidade de "tokens" transportados no arco (i,j) - agregado sobre veiculos
var y {i in Nos, j in Nos: i != j} >= 0;

# ======== FUNCAO OBJETIVO ========
minimize CustoTotal:
    sum {r in Veiculos, i in Nos, j in Nos: i != j}
        Custo[i,j] * x[r,i,j];

# ======== RESTRICOES ========

# R1 - Cada cliente e visitado por exatamente um veiculo
R1 {j in Clientes}:
    sum {r in Veiculos, i in Nos: i != j} x[r,i,j] = 1;

# R2 - Cada veiculo sai do deposito exatamente uma vez
R2 {r in Veiculos}: sum {j in Clientes} x[r,Deposito,j] = 1;

# R3 - Conservacao de fluxo de rota por veiculo:
#      numero de vezes que o veiculo r chega ao cliente j = numero de vezes que sai
R3 {r in Veiculos, j in Clientes}:
    sum {i in Nos: i != j} x[r,i,j] = sum {i in Nos: i != j} x[r,j,i];

# R4 - Restricao de capacidade: carga total na rota do veiculo r <= capacidade
R4 {r in Veiculos}:
    sum {i in Nos, j in Clientes: i != j}
        Demanda[j] * x[r,i,j] <= Capacidade;

# R5 - Balanco de fluxo no deposito: envia n tokens (net)
R5: sum {j in Clientes} y[Deposito,j] - sum {j in Clientes} y[j,Deposito] = n;

# R6 - Balanco de fluxo em cada cliente: consome exatamente 1 token
R6 {i in Clientes}:
    sum {j in Nos: j != i} y[j,i] -
    sum {j in Nos: j != i} y[i,j] = 1;

# R7 - Fluxo de tokens limitado pelos arcos ativos (agregado sobre veiculos)
R7 {i in Nos, j in Nos: i != j}:
    y[i,j] <= n * (sum {r in Veiculos} x[r,i,j]);

solve;


# Resumo dos resultados
printf "\n================ RESULTADOS ================\n";
printf "Custo total das rotas:   %12.2f\n", CustoTotal;

printf "\nRotas:";
for {r in Veiculos} {
   printf "\nVeiculo %d:\n", r;
   display {i in Nos, j in Nos: i != j && x[r,i,j] = 1} x[r,i,j];
}

printf "\nCarga transportada:\n";
for {r in Veiculos} {
   printf "Veiculo %d: %6.2f\n",
      r,
      sum {i in Nos, j in Clientes: i != j}
         Demanda[j] * x[r,i,j];
}

printf "\nCarga ociosa:\n";
for {r in Veiculos} {
   printf "Veiculo %d: %6.2f\n",
      r,
      Capacidade -
      sum {i in Nos, j in Clientes: i != j}
         Demanda[j] * x[r,i,j];
}
printf "===========================================\n";

end;