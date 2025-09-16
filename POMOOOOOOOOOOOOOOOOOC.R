############################################################
# AVD2 – MINI SCRIPT (přímočarý, s rozcestníkem „KDY POUŽÍT“)
# Tip: v každém bloku jen nahraď P / data svým zadáním.
############################################################

set.seed(123)

############################################################
## [1] P^n a stacionární rozdělení π
## KDY POUŽÍT:
##  - "za n kroků / pozítří / po 3 krocích"  -> P^n
##  - "po dlouhé době / stacionárně / limitně" -> π
## JAK ČÍST:
##  - prvek (i,j) v P^n = p^(n)_{ij} = Pr(X_{t+n}=j | X_t=i)
##  - πP=π, sum(π)=1 → dlouhodobé pravděpodobnosti stavů
############################################################
cat("\n[1] P^n a π\n")

# Příklad (nahraď svou maticí P):
P <- matrix(c(0,   0.5, 0.5,
              0.25,0.5, 0.25,
              0.25,0.25,0.5),
            nrow=3, byrow=TRUE,
            dimnames=list(c("h","d","s"), c("h","d","s")))
print(P)

# n-krokové přechody (např. n=2) – OPRAVENO: zachováme názvy řádků/sloupců
n_pow <- 2
if(n_pow == 0){
  Pn <- diag(nrow(P)); rownames(Pn) <- rownames(P); colnames(Pn) <- colnames(P)
} else {
  Pn <- P
  if(n_pow > 1) for(k in 2:n_pow) Pn <- Pn %*% P
}
cat("P^n:\n"); print(round(Pn,4))
cat("p^(2)_{ds} = ", Pn["d","s"], "\n")

# stacionární rozdělení π: (P^T - I)x = 0, poslední řádek sum=1
A <- t(P - diag(nrow(P))); A[nrow(P),] <- 1
pi <- solve(A, c(rep(0, nrow(P)-1), 1)); names(pi) <- rownames(P)
cat("π (stacionární):\n"); print(round(pi,4))

############################################################
## [2] Absorpční řetězec: N, doba do konce t, pravděpodobnosti B
## KDY POUŽÍT:
##  - "skončí / dojde / pravděpodobnost, že skončí v ...",
##    "očekávaný čas do ...", "absorbuje se"
## POSTUP:
##  - přeuspořádej P do tvaru [Q R; 0 I] (tranzientní vs. absorpční)
##  - N=(I-Q)^(-1);  t=N*1;  B=N*R
############################################################
cat("\n[2] Absorpční řetězec (N, t, B)\n")

# Příklad (opilec; a,f absorpční). Nahraď vlastní P:
P_abs <- matrix(c(
  1,   0,   0,   0,   0,   0,
  0.5, 0,   0.5, 0,   0,   0,
  0,   0.5, 0,   0.5, 0,   0,
  0,   0,   0.5, 0,   0.5, 0,
  0,   0,   0,   0.5, 0,   0.5,
  0,   0,   0,   0,   0,   1),
  nrow=6, byrow=TRUE,
  dimnames=list(c("a","b","c","d","e","f"), c("a","b","c","d","e","f")))
print(P_abs)

# Vyber tranzientní (S) a absorpční (T) stavy:
S <- c("b","c","d","e"); T <- c("a","f")
Q <- P_abs[S, S]; R <- P_abs[S, T]

# N, t, B
N <- solve(diag(nrow(Q)) - Q)
t <- N %*% rep(1, nrow(N))
B <- N %*% R

cat("N (fundamentální):\n"); print(round(N,3))
cat("t = N*1 (oček. kroky do absorpce):\n"); print(drop(t))
colnames(B) <- T; rownames(B) <- S
cat("B = pravděpodobnost absorpce v a/f:\n"); print(round(B,3))

############################################################
## [3] Obnovovací model („součástky“) – stacionární počty
## KDY POUŽÍT:
##  - "stacionární/limitní počty kusů ve věku 1/2/3",
##    "kolik kusů se týdně vymění"
## MODEL:
##  - stavy = věk (1,2,3), sloupec 1 = výměna (nová)
##  - ř.1: [f1, 1-f1, 0];  ř.2: [f2, 0, 1-f2];  ř.3: [1,0,0]
## VÝSTUP:
##  - π ... podíly;  a = N_total * π ... počty
############################################################
cat("\n[3] Součástky – stacionární počty (N_total=1000)\n")

f1 <- 0.04           # selhání v 1. týdnu
f2 <- 0.25           # (nebo 0.24 přesně dle textu)
P_parts <- matrix(c(
  f1,     1-f1, 0,
  f2,     0,    1-f2,
  1.0,    0,    0),
  nrow=3, byrow=TRUE,
  dimnames=list(c("week1","week2","week3"), c("week1","week2","week3")))
print(P_parts)

A2 <- t(P_parts - diag(3)); A2[3,] <- 1
pi_parts <- solve(A2, c(0,0,1)); names(pi_parts) <- rownames(P_parts)
N_total <- 1000
a <- N_total * pi_parts

cat("π (podíly):\n"); print(round(pi_parts,6))
cat("a (počty z 1000 ks):\n"); print(round(a,4))
cat("Kontrola aP ~ a:\n"); print(round(matrix(a,1) %*% P_parts,4))
# Kolik se týdně vymění (tok do sloupce 1):
repl <- a["week1"]*f1 + a["week2"]*f2 + a["week3"]*1
cat("Výměny / týden (≈ počet nových):", round(repl,4), "\n")

############################################################
## [4] DP zásoby (Wagner–Whitin) – minimální náklad a plán
## KDY POUŽÍT:
##  - "fixní náklad objednávky C_p, sklad C_s, známé poptávky"
##  - chtějí: "optimální okamžiky a velikosti objednávek"
## POSTUP:
##  - N[i,j]=C_p + C_s * sum_{k=i..j} (t_k - t_i) q_k
##  - F(j)=min_{i<=j} {F(i-1)+N[i,j]}, F(0)=0; backtracking → plán
############################################################
cat("\n[4] DP zásoby – plán\n")

Cp <- 70; Cs <- 1
q <- c(40,50,30,20,20,15,4)
t_pts <- c(0,1,2,3,4,6,8)
nT <- length(q)

# Tabulka jednorázových nákladů
Nmat <- matrix(Inf, nT, nT)
for(i in 1:nT){
  for(j in i:nT){
    Nmat[i,j] <- Cp + Cs * sum((t_pts[i:j] - t_pts[i]) * q[i:j])
  }
}
cat("N[i,j]:\n"); print(Nmat)

# DP rekurze + back
F <- numeric(nT+1); back <- integer(nT)
for(j in 1:nT){
  best <- Inf; arg <- NA
  for(i in 1:j){
    val <- F[i] + Nmat[i,j]   # F[i] = F(i-1)
    if(val < best){ best <- val; arg <- i }
  }
  F[j+1] <- best; back[j] <- arg
}
cat("Min náklad F(n):", F[nT+1], "\n")

# Rekonstrukce bloků a velikostí
ord <- c(); pos <- nT
while(pos>0){ i <- back[pos]; ord <- c(i,ord); pos <- i-1 }
order_times <- t_pts[ord]
order_sizes <- numeric(length(ord))
for(k in seq_along(ord)){
  i <- ord[k]; j <- if(k<length(ord)) ord[k+1]-1 else nT
  order_sizes[k] <- sum(q[i:j])
}
cat("Časy objednávek:\n"); print(order_times)
cat("Velikosti objednávek:\n"); print(order_sizes)

############################################################
## [5] Parametrická P(θ) + optimum (např. Laffer t)
## KDY POUŽÍT:
##  - "matice závislá na parametru", "najděte maximum výnosu"
## POSTUP:
##  - pro každé θ: π(θ) ze πP(θ)=π; spočti metriku; najdi max/min
############################################################
cat("\n[5] P(t) → π(t) → výnos(t) a optimum\n")

# Příklad (Z,M,H) – nahraď si dle zadání
P_of_t <- function(t){
  matrix(c(
    0.6+0.4*t, 0.3-0.3*t, 0.1-0.1*t,
    0.2+0.8*t, 0.6-0.6*t, 0.2-0.2*t,
    0.1+0.9*t, 0.2-0.2*t, 0.7-0.7*t),
    3, byrow=TRUE, dimnames=list(c("Z","M","H"), c("Z","M","H")))
}
y <- c(Z=0, M=30000, H=100000)        # výplaty/ příjmy ve stavech
grid <- seq(0,1,by=0.01)
R <- numeric(length(grid))
for(g in seq_along(grid)){
  tpar <- grid[g]
  Ptmp <- P_of_t(tpar)
  A3 <- t(Ptmp - diag(3)); A3[3,] <- 1
  pi_t <- solve(A3, c(0,0,1))
  R[g] <- tpar * sum(pi_t * y)        # např. daňový výnos na osobu
}
t_star <- grid[which.max(R)]
cat("t* ~", t_star, " s max. metrikou\n")

############################################################
## [6] (volitelné) Krátká simulace DTMC – sanity check
## KDY POUŽÍT:
##  - chceš ověřit analytiku numericky (Monte Carlo)
############################################################
cat("\n[6] Simulace řetězce na n kroků (příklad s 'Oz')\n")

sim_steps <- 10
state_names <- rownames(P); i <- match("d", state_names)  # start ve 'd'
path <- state_names[i]
for(step in 1:sim_steps){
  i <- sample(seq_len(nrow(P)), size=1, prob=P[i,]); path <- c(path, state_names[i])
}
print(path)

cat("\n== HOTOVO ==\n")
