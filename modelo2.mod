############################
# CVRP 2 - Assignment + MTZ
############################

# Conjuntos
set V;              # nós (0 = depósito)
set C within V;     # clientes (sem o 0)

# Parâmetros
param c {V,V};      # custo
param d {C};        # demanda
param Q;            # capacidade
param p;            # número de veículos

# Savings (calculado automaticamente)
param s {i in C, j in C: i != j} :=
    c[i,0] + c[0,j] - c[i,j];

# Variáveis
var x {i in V, j in V: i != j} binary;
var y {i in C} >= 0;

############################
# Função objetivo
############################

maximize TotalSavings:
   sum {i in C, j in C: i != j}
      s[i,j] * x[i,j];

############################
# Restrições
############################

# (1) p rotas saem do depósito
s.t. Depot:
   sum {j in C} x[0,j] = p;

# (2) Cada cliente tem exatamente 1 entrada
s.t. InDegree {j in C}:
   sum {i in V: i != j} x[i,j] = 1;

# (3) No máximo 1 saída de cada cliente
s.t. OutDegree {i in C}:
   sum {j in V: j != i} x[i,j] <= 1;

# (4) MTZ - eliminação de subtours + capacidade
s.t. MTZ {i in C, j in C: i != j}:
   y[i] + d[j]*x[i,j] - Q*(1 - x[i,j]) <= y[j];

# (5) Limites da variável auxiliar
s.t. LoadLower {i in C}:
   y[i] >= d[i];

s.t. LoadUpper {i in C}:
   y[i] <= Q;