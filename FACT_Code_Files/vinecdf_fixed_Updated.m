function C = vinecdf_fixed_Updated(u,theta12,theta23,theta132)
% FAST trivariate C-vine CDF
%
% Variable 1 = QR
% Variable 2 = PR
% Variable 3 = TWL
%
% theta12  = QR-PR
% theta23  = PR-TWL
% theta132 = QR-TWL | PR

if size(u,2) ~= 3
    error('Input u must be n x 3.');
end

u1 = u(:,1);   % QR
u2 = u(:,2);   % PR
u3 = u(:,3);   % TWL

n = size(u,1);

C = zeros(n,1);

% Number of Gauss-Legendre points
nGL = 20;

[x,w] = gaussLegendre(nGL);

% Transform nodes from [-1,1] to [0,1]
x = (x+1)/2;
w = w/2;

for q = 1:nGL

    % Integration variable
    t = u2 .* x(q);

    % QR | PR
    h1 = frankHfunc(u1,t,theta12);

    % TWL | PR
    h3 = frankHfunc(u3,t,theta23);

    % QR-TWL | PR
    Ccond = frankCDF(h1,h3,theta132);

    % Numerical integration
    C = C + u2 .* w(q) .* Ccond;

end

% Numerical protection
C = max(min(C,1),0);

end


%% ============================================================
% Frank h-function
% ============================================================

function h = frankHfunc(u,v,theta)

if abs(theta) < 1e-10
    h = u;
    return
end

a = expm1(-theta.*u);
b = expm1(-theta.*v);
d = expm1(-theta);

numerator = exp(-theta.*v).*a;
denominator = d + a.*b;

h = numerator./denominator;

h = max(min(h,1),0);

end


%% ============================================================
% Frank CDF
% ============================================================

function C = frankCDF(u,v,theta)

if abs(theta) < 1e-10
    C = u.*v;
    return
end

a = expm1(-theta.*u);
b = expm1(-theta.*v);
d = expm1(-theta);

arg = 1 + (a.*b)./d;

arg = max(arg,realmin);

C = -log(arg)./theta;

C = max(min(C,1),0);

end


%% ============================================================
% Gauss-Legendre nodes and weights
% ============================================================

function [x,w] = gaussLegendre(n)

k = (1:n-1)';

beta = k./sqrt(4*k.^2-1);

J = diag(beta,1)+diag(beta,-1);

[V,D] = eig(J);

x = diag(D);

[x,idx] = sort(x);

V = V(:,idx);

w = 2*(V(1,:).^2)';

end