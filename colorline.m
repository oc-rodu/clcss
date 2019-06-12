function hh=colorline(x, y, c,lw)
% colorline trajectory color plot.
%  colorline(X,Y,C,lw) colors parametric curve (X,Y)(s) according to C(s). 
% with linewidth lw, default is lw=1;
if nargin < 4
    lw=1;
end
if isrow(x)
   x=x.'; 
end

if isrow(y)
   y=y.'; 
end

if isrow(c)
   c=c.'; 
end

% X=[x x];
%following is original
% hh=surface('XData', X,        ... % N.B.  XYC Data must have at least 2 cols.
% 	'YData', [y y],             ...
% 	'ZData', X.*0, ...
% 	'CData', [c c],             ...
% 	'FaceColor', 'none',        ...
% 	'EdgeColor', 'interp',      ...
% 	'Marker', 'none','Linewidth',lw);

hh=surface([x x], [y y], [c c], ...
	'FaceColor', 'none',        ...
	'EdgeColor', 'interp',      ...
	'Marker', 'none','Linewidth',lw);

% X=[x x];
% hh=surface('XData', X,        ... % N.B.  XYC Data must have at least 2 cols.
% 	'YData', [y y],             ...
% 	'ZData', [c c], ...
% 	'FaceColor', 'none',        ...
% 	'EdgeColor', 'interp',      ...
% 	'Marker', 'none','Linewidth',lw);


% uistack(hh,'bottom')
end
