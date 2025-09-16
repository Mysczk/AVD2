# Markovovy řetězce – README (AVD2)
---

## 1) Přechodová matice a Markovská vlastnost

* Řetězec \$X\_0, X\_1, \dots\$ nad konečnou množinou stavů \$S={1,\dots,s}\$.
* **Homogenní DTMC** (v diskrétním čase):

$$
p_{ij} = \Pr\{X_{n+1}=j \mid X_n=i\}, \qquad P = [p_{ij}], \quad \sum_{j=1}^s p_{ij} = 1.
$$

* **Počáteční rozdělení** (řádkový vektor) \$\pi^{(0)}\$.

---

## 2) Rozdělení po \$n\$ krocích & Chapman–Kolmogorov

* Rozdělení po \$n\$ krocích:

$$
\pi^{(n)} = \pi^{(0)} P^{\,n}.
$$

* Prvek \$(i,j)\$ v \$P^{,n}\$ je \$p^{(n)}\_{ij} = \Pr{X\_n=j\mid X\_0=i}\$.
* Chapman–Kolmogorov:

$$
P^{\,t+u} = P^{\,t} P^{\,u}.
$$

---

## 3) Stacionární rozdělení a konvergence

* **Stacionární rozdělení**:

$$
\pi = \pi P,\qquad \sum_{i=1}^s \pi_i = 1.
$$

* Pro **nerozložitelný a aperiodický** (regulární) řetězec platí konvergence:

$$
\pi^{(0)} P^{\,n} \;\longrightarrow\; \pi\quad (n\to\infty).
$$

---

## 4) Absorpční řetězce

* Po vhodném přeuspořádání stavů má \$P\$ tvar

$$
P = \begin{bmatrix}
Q & R \\
0 & I
\end{bmatrix},
$$

kde \$Q\$: tranzient \$\to\$ tranzient, \$R\$: tranzient \$\to\$ absorpční.

* **Fundamentální matice**, **doby** a **pravděpodobnosti absorpce**:

$$
N = (I - Q)^{-1} = I + Q + Q^2 + \cdots,\qquad
 t = N\,\mathbf{1},\qquad
 B = N R.
$$

* **Blokové mocnění**:

$$
P^{\,n} = \begin{bmatrix}
Q^{\,n} & (I+Q+\cdots+Q^{\,n-1})R \\
0 & I
\end{bmatrix},
\qquad Q^{\,n} \to 0.
$$

---

## 5) Model obnovy ("věk součástky")

* Stavy = věk \$1,\dots,m\$ (sloupec 1 = výměna = "nová").
* S **podmíněnými** pravděpodobnostmi selhání \$a\_i\$ a kumulovanými spolehlivostmi \$r\_i = \sum\_{k=i}^m a\_k\$ platí:

$$
p_{i1} = \frac{a_i}{r_i},\qquad
p_{i,i+1} = \frac{r_{i+1}}{r_i}\quad (i=1,\dots,m-1),\qquad
\text{poslední řádek } [1,0,\dots,0].
$$

* **Stacionární podíly a počty** při celkovém počtu \$N\$:

$$
\pi = \pi P,\ \sum_i \pi_i = 1,\qquad a = N\,\pi.
$$

---

## 6) Řetězec s odměnami (rewards) – stručně

* Okamžitá odměna / výnos \$q\$ po stavech (nebo po přechodech).
* **Kumulovaný výnos do \$n\$ kroků**:

$$
v(n) = (I + P + P^2 + \cdots + P^{\,n-1})\, q.
$$

---

## 7) Fundamentální matice regulárního MŘ (ergodická analýza)

* Nechť \$A = \mathbf{1},\pi\$ je **limitní matice** (každý řádek je \$\pi\$). Pak:

$$
Z = (I - P + A)^{-1} = I + (P - A) + (P - A)^2 + \cdots,
$$

s vlastnostmi

$$
\alpha Z = \alpha,\qquad Z\mathbf{1} = \mathbf{1},\qquad ZP = Z + A - I.
$$

---

## 8) Spojitý čas (CTMC) – orientačně

* Generátor \$Q=\[q\_{ij}]\$, přechodová matice v čase \$t\$:

$$
P(t) = e^{\,tQ},\qquad \frac{d}{dt}P(t) = P(t)Q = QP(t),
$$

* Doba setrvání ve stavu \$i\$ je \$\mathrm{Exp}(-q\_{ii})\$.

---

## Rychlý rozcestník (co použít podle zadání)

* **„Za \$n\$ kroků“** → \$P^{,n}\$, případně \$\pi^{(0)} P^{,n}\$.
* **„Po dlouhé době / stacionárně“** → \$\pi = \pi P\$, \$\sum \pi = 1\$.
* **„Skončí / dojde / za jak dlouho“** → \$P = \begin{bmatrix}Q\&R\0\&I\end{bmatrix}\$, pak \$N, t, B\$.
* **„Součástky / věk / výměna“** → sestav \$P\$ dle \$a\_i, r\_i\$, spočti \$\pi\$, pak \$a = N\pi\$.
* **„Výnosy / odměny“** → \$v(n) = (I + P + \cdots + P^{,n-1})q\$.
