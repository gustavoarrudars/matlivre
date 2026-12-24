function dumpall(s, f)
fid = fopen(f,'w'); rec(fid,'',s); fclose(fid);
end
function rec(fid,p,v)
if isstruct(v)
  n = fieldnames(v);
  for k=1:numel(v), for i=1:numel(n), rec(fid,sprintf('%s.%s',p,n{i}),v(k).(n{i})); end, end
elseif iscell(v)
  for k=1:numel(v), rec(fid,sprintf('%s{%d}',p,k),v{k}); end
elseif isnumeric(v)||islogical(v)
  v=full(double(v)); s=size(v);
  fprintf(fid,'%s %d %d',p,s(1),s(2)); fprintf(fid,' %.17g',real(v(:))); fprintf(fid,'\n');
end
end
