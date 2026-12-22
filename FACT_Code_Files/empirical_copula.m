function C_emp = empirical_copula(U1, U2)

n = length(U1);
C_emp = zeros(n,1);

for i = 1:n
    C_emp(i) = sum(U1 <= U1(i) & U2 <= U2(i)) / n;
end
end