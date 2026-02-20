############################
# CVRP 1 - Flow formulation
############################

# Conjuntos
set V;                 # nós (inclui depósito 0)
set C within V;        # clientes (sem o 0)
set R;                 # veículos

# Parâmetros
param c {V,V};         # custo
param d {C};           # demanda
param Q;               # capacidade
param p;               # número de veículos

# Variável de decisão
var x {r in R, i in V, j in V: i != j} binary;

############################
# Função objetivo
############################

minimize TotalCost:
   sum {r in R, i in V, j in V: i != j}
      c[i,j] * x[r,i,j];

############################
# Restrições
############################

# (2) Cada cliente visitado exatamente uma vez
s.t. Visit {j in C}:
   sum {r in R, i in V: i != j}
      x[r,i,j] = 1;

# (3) Cada veículo sai do depósito uma vez
s.t. LeaveDepot {r in R}:
   sum {j in C}
      x[r,0,j] = 1;

# (4) Conservação de fluxo
s.t. Flow {r in R, j in V}:
   sum {i in V: i != j} x[r,i,j]
   =
   sum {i in V: i != j} x[r,j,i];

# (5) Restrição de capacidade
s.t. Capacity {r in R}:
   sum {i in V, j in C: i != j}
      d[j] * x[r,i,j] <= Q;

############################
# (6) Eliminação de subtours
############################

set SUBSETS;

s.t. SubtourElim {S in SUBSETS}:
   sum {r in R, i in S, j in S: i != j}
      x[r,i,j] <= card(S) - 1;
