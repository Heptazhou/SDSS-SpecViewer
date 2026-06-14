# Copyright (C) 2025-2026 Heptazhou <zhou@0h7z.com>
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as
# published by the Free Software Foundation, version 3.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

using Exts

@time if abspath(PROGRAM_FILE) == @__FILE__
	run(`pixi update $ARGS`, devnull)
	run(`pixi ls -x`, devnull)
	f = "pixi.lock"
	r = r"\"\w[^\"]*\[[^\]]*\K(?<!\\)(?=\"[^\]]*\]\")"
	s = readstr(f)
	s = replace(s, r"^( +)- [^: ]+\K:(?= )"m => "\0")
	s = replace(s, r"^( +)(?:\w+): (\[\]|\{\})\n"m => "")
	s = replace(s, r"^( +)(license(_family)?|md5): .+\n"m => "")
	s = replace(s, [Regex(s"^( +)(?:\w+):\K(\n\1- )([^\n\0]+)" * s"\2(.+)"^(n - 1) * s"$(?!\2)", "m") =>
		SubstitutionString(" [" * join(("\"\\$(i + 2)\"" for i ∈ 1:n), ", ") * "]") for n ∈ 1:99]...)
	s = replace(s, string("\0") => ":")
	s = replace(s, r"^( +)run_exports\K:(\n\1\1)(\w.+)$(?!\2)"m => s": { \3 }")
	s = replace(s, r"^( +)run_exports\K:(\n\1\1)(\w.+)\2(\w.+)$(?!\2)"m => s": { \3, \4 }")
	s = replace(s, r"^( +)run_exports\K:(\n\1\1)(\w.+)\2(\w.+)\2(\w.+)$(?!\2)"m => s": { \3, \4, \5 }")
	while contains(s, r)
		global s = replace(s, r => "\\")
	end
	write(f, s)
end

