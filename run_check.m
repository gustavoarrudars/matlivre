function run_check()
% Runs every case of cases.json in a clean workspace, compares the command window text with the
% text recorded in MatLivre ("want") and writes results.json and results.txt next to this file.
here = strrep(fileparts(mfilename('fullpath')), '\', '/');
list = jsondecode(fileread([here '/cases.json']));
if ~iscell(list), list = num2cell(list); end
rep = fopen([here '/results.txt'], 'w', 'n', 'UTF-8');
fprintf(rep, '%s %s\n', version, computer);
out = cell(1, numel(list)); bad = 0;
warning('off', 'all');
for k = 1:numel(list)
    c = list{k};
    d = strrep(tempname, '\', '/'); mkdir(d);
    f = c.files; if ~iscell(f), f = num2cell(f); end
    for j = 1:numel(f)
        put([d '/' f{j}.name], strrep(f{j}.text, '{DIR}', d));
    end
    m = ['case_' c.tag '_main'];
    put([d '/' m '.m'], strrep(c.src, '{DIR}', d));
    addpath(d);
    got = '';
    try
        got = evalc(['evalin(''base'', ''' m ''')']);
    catch e
        got = sprintf('Error: %s\n', e.message);
    end
    evalin('base', 'clear all'); evalin('base', 'clear global'); fclose_others(rep);
    warning('off', 'all');
    path_off(d);
    try, rmdir(d, 's'); catch, end
    got = strrep(strrep(got, sprintf('\r\n'), newline), d, '{DIR}');
    ok = strcmp(regexprep(got, '\n\n+', newline), regexprep(c.want, '\n\n+', newline));   % blank lines aside
    out{k} = struct('tag', c.tag, 'ok', ok, 'got', got);
    if ~ok
        bad = bad + 1;
        fprintf(rep, '\n#### %s\n%s', c.tag, regexprep(got, {'\n\n+', '<a href[^>]*>', '</a>'}, {newline, '', ''}));
    end
end
fprintf(rep, '\n%d of %d cases differ\n', bad, numel(list)); fclose(rep);
put([here '/results.json'], jsonencode(out));
fprintf('%d of %d cases differ\n', bad, numel(list));
end

function put(f, t)
p = fileparts(f); if ~exist(p, 'dir'), mkdir(p); end
h = fopen(f, 'w', 'n', 'UTF-8'); fwrite(h, unicode2native(t, 'UTF-8'), 'uint8'); fclose(h);
end

function path_off(d)
p = strsplit(path, pathsep);
for q = p(startsWith(strrep(p, '\', '/'), d)), rmpath(q{1}); end
end

function fclose_others(keep)
for h = fopen('all'), if h ~= keep, fclose(h); end, end
end
