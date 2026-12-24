function run_models(dynare_folder)
% Runs the Dynare models of models/ in MATLAB and compares oo_ with the values of dumps/, which
% are from MatLivre with Dynare 7.1. dynare_folder: the "matlab" folder of a Dynare installation.
here = strrep(fileparts(mfilename('fullpath')), '\', '/');
addpath(dynare_folder); addpath(here);
rep = fopen([here '/models.txt'], 'w');
fprintf(rep, '%s\nDynare %s\n', version, dynare_version);
back = pwd; list = dir([here '/dumps/*.txt']);
for k = 1:numel(list)
    [~, m] = fileparts(list(k).name);
    d = tempname; mkdir(d); copyfile([here '/models/*'], d); cd(d);
    try
        evalin('base', 'clear all');
        evalc(['evalin(''base'', ''dynare ' m ' noclearall nolog'')']);
        evalin('base', ['global oo_, dumpall(oo_, ''' m '.txt'')']);
        compare(rep, m, [here '/dumps/' m '.txt'], [m '.txt']);
    catch e
        fprintf(rep, '\n== %s: %s\n', m, e.message);
    end
    fclose_others(rep); cd(back);
    try, rmdir(d, 's'); catch, end
end
fclose(rep); type([here '/models.txt']);
end

function compare(rep, m, f1, f2)
a = readdump(f1); b = readdump(f2); names = union(a.keys, b.keys); n = 0; worst = 0; t = '';
for k = 1:numel(names)
    q = names{k};
    if contains(lower(q), 'time'), continue; end
    if ~a.isKey(q), t = sprintf('%s   %s only in MATLAB\n', t, q); continue; end
    if ~b.isKey(q), t = sprintf('%s   %s only in MatLivre\n', t, q); continue; end
    x = a(q); y = b(q);
    if numel(x) ~= numel(y) || any(x(1:2) ~= y(1:2))
        t = sprintf('%s   %s size %dx%d in MatLivre, %dx%d in MATLAB\n', t, q, x(1), x(2), y(1), y(2)); continue;
    end
    x = x(3:end); y = y(3:end); s = max([1; abs(x(isfinite(x)))]);
    same = x == y | (isnan(x) & isnan(y)); g = abs(x - y)/s; g(same) = 0; g(isnan(g)) = Inf;
    g = max([0; g]); n = n + 1; worst = max(worst, g);
    if g > 1e-9, t = sprintf('%s   %s %.1e\n', t, q, g); end
end
lines = strsplit(strtrim(t), newline); count = numel(lines) - isempty(strtrim(t));
fprintf(rep, '\n== %s: %d fields equal in size, largest relative difference %.1e, %d listed\n', m, n, worst, count);
fprintf(rep, '%s\n', strjoin(lines(1:min(end, 25)), newline));
end

function r = readdump(f)
r = containers.Map; t = strsplit(strtrim(fileread(f)), newline);
for k = 1:numel(t)
    [q, v] = strtok(t{k}); r(q) = sscanf(v, '%f');
end
end

function fclose_others(keep)
for h = fopen('all'), if h ~= keep, fclose(h); end, end
end
