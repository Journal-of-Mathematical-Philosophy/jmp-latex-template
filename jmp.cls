%% jmp.cls — Journal of Mathematical Philosophy article class v0.92
%% B5, single column, STIX Two Text/Math, sans display type from the website.
%% Built on the standard article class. Compile: lualatex + biber.
%%
%% Copyright (C) 2026 Lennart Ackermans
%%
%% This program is free software: you can redistribute it and/or modify it
%% under the terms of the GNU General Public License as published by the Free
%% Software Foundation, either version 3 of the License, or (at your option)
%% any later version.
%%
%% This program is distributed in the hope that it will be useful, but WITHOUT
%% ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
%% FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
%% more details.
%%
%% You should have received a copy of the GNU General Public License along
%% with this program. If not, see <https://www.gnu.org/licenses/>.

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{jmp}[2026/10/15 v0.92 Journal of Mathematical Philosophy]
\vbadness=500

%% ---- Language ----------------------------------------------------------------
%% \documentclass[british]{jmp}. A class option and not the author's
%% \usepackage: babel must precede csquotes, biblatex and microtype, all three
%% loaded here. Settles hyphenation, the reference list's date form and the
%% acknowledgments heading only; punctuation and the bibliography are pinned to
%% Chicago at their load points below. \jmp@pdflang is the same choice as a BCP 47 tag, for hyperref's
%% pdflang — babel does not set it and hyperref omits it unless asked.
%% \jmp@acktitle is the acknowledgments heading in that variety's spelling.
\newcommand*{\jmp@lang}{american}
\newcommand*{\jmp@pdflang}{en-US}
\newcommand*{\jmp@acktitle}{Acknowledgments}
\DeclareOption{american}{\renewcommand*{\jmp@lang}{american}%
  \renewcommand*{\jmp@pdflang}{en-US}%
  \renewcommand*{\jmp@acktitle}{Acknowledgments}}
\DeclareOption{british}{\renewcommand*{\jmp@lang}{british}%
  \renewcommand*{\jmp@pdflang}{en-GB}%
  \renewcommand*{\jmp@acktitle}{Acknowledgements}}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax
\LoadClass[11pt,twoside]{article}

%% ---- Page: B5, small symmetric margins (screen reading, no gutter shift) ----
\RequirePackage[paperwidth=176mm,paperheight=250mm,top=25mm,bottom=18mm,
  left=22mm,right=22mm,head=13.6pt,headsep=7mm,footskip=11mm]{geometry}

%% \parskip rigid: article's `plus 1pt' is give the rubber leading below already
%% supplies, line by line rather than paragraph by paragraph.
\setlength{\parskip}{0pt}
\setlength{\parindent}{17pt}

%% ---- List spacing -----------------------------------------------------------
%% article's 11pt values (9pt around the list, 4.5pt between items) are cut for
%% a wider measure and read as a gap on a B5 page. Set here rather than with
%% enumitem's \setlist so an author may load enumitem, enumerate or paralist
%% without a clash: these are the parameters every list package builds on.
%%
%% Both names have to be set: \normalsize ends with \let\@listi\@listI, so a
%% definition of \@listi alone is discarded at the first size change and back.
%% The trailing \@listi puts the values in force now.
%%
%% \topsep reaches beyond lists — `quote' takes its space from it, and so do
%% amsthm's theorems (\thm@space@setup is \thm@preskip=\topsep, halved by
%% \theoremstyle{remark}). Both tighten to 4pt with the lists, which is
%% intended. Levels ii and iii are article's; they are already tighter.
%%
%% A point of stretch and no shrink, for the reason the rubber leading below
%% exists: a \flushbottom page should be made up out of every line on it, not
%% out of whichever skips happen to be elastic. It is not zero — the page
%% carrying the figure and the table has few lines and so little rubber
%% leading, and with rigid list glue it cannot be filled (underfull \vbox,
%% badness 733, reported because \vbadness is 500).
%%
%% \partopsep is zeroed: article adds it to \topsep only when a blank line
%% precedes the list, so the same list would set 4pt above it here and 7pt
%% there, on a distinction invisible in the source. It is set globally rather
%% than in \@listi, hence restated here. A blank line still decides what
%% follows the list: without one the next text continues the paragraph
%% unindented, with one it starts a new one and takes \parindent.
\def\@listi{\leftmargin\leftmargini
            \parsep    2\p@ \@plus\p@
            \topsep    4\p@ \@plus\p@
            \itemsep   2\p@ \@plus\p@
            \partopsep 0\p@}
\let\@listI\@listi
\@listi

%% ---- Rubber leading ---------------------------------------------------------
%% Give on every line, so that a \flushbottom page is made up out of all of its
%% lines rather than out of whichever skip on it happens to be elastic. It
%% costs the baseline grid — a short page moves every baseline on it — but at a
%% fifth of a point over 40 lines that is under a line of drift at the foot,
%% and it buys back the even section and footnote skips \flushbottom otherwise
%% raids.
%%
%% It has to patch \set@fontsize; the `selectfont' hook is the obvious place
%% and the wrong one. \selectfont ends with \UseHook{selectfont} followed by
%% \size@update, which \set@fontsize rebuilds at every size change as
%%
%%     \baselineskip\f@baselineskip\relax
%%     \baselineskip\f@linespread\baselineskip
%%
%% The second line multiplies a glue by a factor, which sends TeX down the
%% <dimen> branch: the glue is coerced to its natural width and nothing follows
%% to rebuild the plus/minus. So \baselineskip comes out rigid after every size
%% change, whatever the hook set. The factor is not the point — \f@linespread
%% of 1 coerces as thoroughly as 1.08, and \linespread{x} is \set@fontsize{x}
%% at the current size, so neither dropping \linespread nor moving the leading
%% into the \fontsize calls would help.
%%
%% The give is therefore re-applied after the multiplication. \dimexpr performs
%% the coercion deliberately, so the plus and minus are scanned as part of the
%% glue instead of dropped. \normalbaselineskip picks the result up on the next
%% line of \size@update; \strutbox takes its natural width, so struts are
%% unaffected.
%%
%% \size@update runs only when the size actually changes and \let's itself to
%% \relax afterwards, so if this ever breaks the symptom is a rigid
%% \baselineskip in one size and a rubber one in another. \the\baselineskip
%% shows it.
\RequirePackage{etoolbox}
\patchcmd{\set@fontsize}{\normalbaselineskip\baselineskip}
  {\baselineskip\dimexpr\baselineskip\relax plus.3pt minus.1pt\relax
   \normalbaselineskip\baselineskip}{}
  {\ClassWarning{jmp}{Could not make \string\baselineskip\space elastic:
   \string\size@update\space is not what this class expects. Pages will be
   made up out of the section and footnote skips alone}}
%% \lineskip needs no such care: nothing in \size@update touches it.
\AddToHook{selectfont}{\lineskip=1pt plus .3pt minus .1pt\relax}

%% article turns on \flushbottom for twoside. Everything on the title page is
%% rigid, so the section before-skip is the only stretchable glue there and
%% absorbs the whole page-filling stretch: the gap above the first \section
%% came out ~8pt wider than above later ones. \raggedbottom keeps every heading
%% skip at its stated size. Do not remove it without re-measuring that gap.
%% One consequence: on a title page short enough to show it the footnotes ride
%% up with the text, footmisc being set to place them after it rather than pin
%% them to the foot (see the Footnotes section).
\raggedbottom
%% The switch has to happen between the two pages. \@textbottom is read while
%% the output routine builds a page, so a test inside \AtBeginShipout would
%% come one page too late — by then the page box is closed. shipout/after fires
%% once the title page has left, before page 2 is built, and \AddToHookNext
%% runs once and clears itself, so pages 3 onwards pay nothing for it.
%% \flushbottom's own \let is local and the hook runs inside \shipout's group,
%% hence the explicit \global; \@texttop is \relax under both settings and
%% needs nothing.
\AddToHookNext{shipout/after}{\global\let\@textbottom\relax}

%% ---- Type ------------------------------------------------------------------
\RequirePackage{fontspec}
\RequirePackage{unicode-math}
\setmainfont{STIX Two Text}[Ligatures=TeX,Numbers=Lining]
%% SizeFeatures, because unicode-math's own thresholds are wrong for a 10.95pt
%% document with 9pt footnotes. An OpenType math font's `ssty' alternates are
%% script and scriptscript designs of the same glyphs, drawn heavier and ~7%
%% larger on the em. unicode-math installs them keyed off the *requested size*
%% alone, at the midpoints of \tf@size/\sf@size/\ssf@size as they stand when
%% \setmathfont runs — here 9.417 and 7.118. 9pt footnote text falls under
%% 9.417, so every formula in a footnote came out in the script design, larger
%% and heavier than the prose around it. Body mathematics was never affected.
%%
%% Sizes wanting the text design: 10.95 (body), 10 (\small, captions,
%% bibliography), 9 (footnotes); wanting script: 7.884 (a body superscript).
%% The boundary belongs in (7.884, 9), and 8.4 is the middle of it. The lower
%% boundary is unicode-math's own, rounded.
%%
%% The mechanism cannot tell a 9pt footnote from a 9pt superscript, so this is
%% as good as it gets. \tiny and \scriptsize (6 and 8pt) stay below 8.4 and so
%% keep the script design; pushing the boundary under 8 to cover them would put
%% it within 0.1pt of the body superscript size, the one size that must land
%% above it. Neither is used by the class or the guide.
\setmathfont{STIX Two Math}[SizeFeatures={
  {Size=8.4-},
  {Size=7.1-8.4, Style=MathScript},
  {Size=-7.1,    Style=MathScriptScript}}]

\IfFontExistsTF{Roboto}{\setsansfont{Roboto}[Ligatures=TeX]}
  {\setsansfont{TeX Gyre Heros}[Ligatures=TeX]}

\IfFontExistsTF{Go Mono}
  {\setmonofont{Go Mono}[Scale=0.87]}{}

%% Sans mathematics for the sans headings, as a math version so that body
%% mathematics stays STIX Two Math. Lete rather than Fira Math, which has
%% neither the script alphabet nor the turnstiles; Lete's x-height is within 4%
%% of Roboto's, so no Scale is needed, and TeX Live finds it by filename.
%%
%% The bold face matches the weight of a heading but is partial: 1524 glyphs to
%% the regular's 4496. The alphabets and the common operators and relations are
%% complete, but only 94 of the regular's 256 operators, 22 of 103 arrows, and
%% none of Miscellaneous Mathematical Symbols-A — \vDash, \neg, \aleph and the
%% angle brackets among the gaps. A gap is a "Missing character" log line and
%% no ink, and the guide discourages mathematics in headings anyway. Swapping
%% in LeteSansMath.otf buys the full set back at book weight.
%%
%% Both faces cannot be combined. \setmathfont's `range' key ignores `version'
%% — a ranged call declares its range in the *current* version whatever version
%% it names, so [version=jmpsans,range=up] silently sets the body text's Latin
%% letters in sans bold. That is unicode-math's own limitation, not a local
%% mistake (latex3/unicode-math 255, 264, 274, 581, all open, plus the manual's
%% warning; 581 is this very case). Do not spend an afternoon rediscovering it.
%% fontspec's FakeBold is no help either: luaotfload does not apply it to a
%% font loaded in math mode.
%%
%% If the font is absent the version is never declared and headings keep the
%% document math font.
\newcommand*{\jmp@sansmath}{}
\IfFontExistsTF{LeteSansMath-Bold.otf}
  {\setmathfont{LeteSansMath-Bold.otf}[version=jmpsans]%
   \renewcommand*{\jmp@sansmath}{\mathversion{jmpsans}\jmp@sansalphabets}}{}

%% unicode-math declares the legacy alphabets for the `normal' and `bold'
%% versions only (latex3/unicode-math 468, open since 2018), so in `jmpsans'
%% they fail, mostly in silence: \mathrm errors, but \mathit{x} and \mathbf{v}
%% simply come out in Computer Modern with nothing in the log. The \sym...
%% equivalents are ordinary Unicode remappings and follow the math version, so
%% each legacy name is pointed at its equivalent for the length of the heading
%% — local to the group titlesec typesets it in, so body mathematics is
%% untouched. Inside a heading \mathrm therefore means the math font's upright
%% rather than the text font's, and \mathsf its sans rather than Roboto, which
%% is what a heading wants: one face, not two.
\newcommand*{\jmp@sansalphabets}{%
  \let\mathrm\symup   \let\mathit\symit     \let\mathbf\symbf
  \let\mathsf\symsf   \let\mathtt\symtt     \let\mathcal\symscr
  \let\mathbb\symbb   \let\mathfrak\symfrak}
%% ---- Language ---------------------------------------------------------------
%% Set by the class option at the top of the file. After fontspec, before
%% microtype, csquotes, hyperref and biblatex, each of which reads the main
%% language at load time. \expandafter because \RequirePackage does not expand
%% its option list.
\expandafter\RequirePackage\expandafter[\jmp@lang]{babel}
\RequirePackage{microtype}
\linespread{1.08}\selectfont
\setlength{\emergencystretch}{1em}

%% ---- Colour (site tokens) ---------------------------------------------------
\RequirePackage{xcolor}
\definecolor{jmpink}{HTML}{000000}
\definecolor{jmpinkii}{HTML}{5A5246}
\definecolor{jmpinkiii}{HTML}{8C8474}
\definecolor{jmprule}{HTML}{505050}
\definecolor{jmpblue}{HTML}{233f9d}
\AtBeginDocument{\color{jmpink}}

\RequirePackage{graphicx}
%% style=american, not the variety of English: left to itself csquotes follows
%% babel and under `british' \enquote gives ‘…’. The guide asks for double
%% marks in both varieties. Fixing `style' also switches autostyle off.
\RequirePackage[style=american]{csquotes}
\newcommand*{\jmp@cmosellip}{.~.~.}
\renewcommand{\mktextelp}{\jmp@cmosellip\@}
\renewcommand{\mktextelpins}[1]{\jmp@cmosellip~[#1]}
\renewcommand{\mktextinselp}[1]{[#1]~\jmp@cmosellip}
\RequirePackage{amsthm}
\RequirePackage{xurl}
\RequirePackage[font=small,labelfont=bf]{caption}
%% Footnotes: the kernel's rule, below any bottom float, marks separated when
%% several coincide, and safe in moving arguments. The layout is footmisc's
%% default (`hang' is not set): the mark in a \footnotemargin-wide box, the
%% text after it, continuation lines back at the margin. Loaded before
%% hyperref — both redefine \@footnotetext and this order works.
\RequirePackage[belowfloats,multiple,stable]{footmisc}
%% Room for a two-digit mark: two digits at 7.7pt plus the 0.25em kern in the
%% mark below come to about 9.9pt, and the box is filled from the left with
%% \hss, so anything narrower let the mark of note 10 hang into the margin.
\setlength{\footnotemargin}{10pt}
%% article's \skip\footins is 10pt, under one \baselineskip (14.69pt), which
%% reads as a continuation of the body. 22pt is about 1.5 line spaces, the rule
%% sitting inside it. The stretch is cut for the reason the heading stretch is
%% (see the Headings section): at 4pt it went on outbidding forty lines
%% offering 8pt between them.
%%
%% `belowfloats' rather than `bottom', which is what makes any of this matter.
%% `bottom' appends a \vfil above the footnote block, and infinite glue takes
%% the whole of a short page: no finite glue stretched at all on any footnoted
%% page, and the shortfall went into one gap above the notes. Without it the
%% page is made up out of its own glue and the footnotes follow the text —
%% which under \flushbottom puts them at the foot anyway, so the one page it
%% can show on is the \raggedbottom title page. What `belowfloats' itself
%% settles is the order when a bottom float and a footnote land together:
%% floats first, notes under them. LaTeX's default is the other way round.
\setlength{\skip\footins}{22pt plus 4pt minus 1pt}
\RequirePackage[psdextra,pdfencoding=auto]{hyperref}
\hypersetup{colorlinks=true,allcolors=jmpblue,pdflang=\jmp@pdflang}

%% \ifhmode\unskip\par\fi before the \small, and it is not decoration.
%%
%% A paragraph's lines are all set with the \baselineskip in force when the
%% paragraph *ends*. \begin{quote} after a line of text — no blank line, which
%% is how a quotation introduced by a colon gets written — leaves TeX in
%% horizontal mode, so this hook fires while the previous paragraph is still
%% open: \small drops \baselineskip to 12.96pt and only then does \@trivlist
%% issue the \par, setting every line of the preceding paragraph on the
%% quotation's leading (measured: 60.93pt against 70.39pt over four lines).
%% Closing the paragraph first puts the \par back before the size change. The
%% \unskip is \@trivlist's own; the \ifhmode keeps this a no-op when there *is*
%% a blank line, where \unskip would eat vertical glue instead.
%%
%% Not applied to the two below, which have the same shape and neither the same
%% exposure nor the same fix. A tabular has to stay inside its paragraph, so a
%% \par there would be the worse bug, and it is all but always reached from
%% vertical mode inside a float. \begin{figure} mid-paragraph is exposed, but
%% moving \small after \@float{figure} would sit between it and the author's
%% [t], and \@ifnextchar would stop seeing the optional argument.
\AtBeginEnvironment{quote}{\ifhmode\unskip\par\fi\small}
%% The journal sets every block quotation one way, so `quotation' is made a
%% `quote' rather than left as a second style an author reaches by accident:
%% article's version indents the first line of each paragraph. Nested rather
%% than \let: hooks are keyed on the name in \begin, so \begin{quotation} only
%% runs the hook above by way of \begin{quote}. Not made an error because the
%% name is a habit, not a mistake.
\renewenvironment{quotation}{\begin{quote}}{\end{quote}}
\AtBeginEnvironment{tabular}{\small}
\AtBeginEnvironment{figure}{\small}

%% ---- Bibliography: Chicago author–date --------------------------------------
\RequirePackage[authordate,backend=biber,natbib=true,footmarkoff,isbn=false,
  compresspages=true,dashed=false,maxcitenames=2,minbibnames=3,maxbibnames=6]{biblatex-chicago}
%% Under `british' the package maps to cms-british.lbx, which supplies the
%% day-month access dates. That mapping is deliberately left alone — the
%% strings are cms-american's, inherited wholesale — and only its typography is
%% amended, \DefineBibliographyExtras appending to what cms-british declares.
%%
%% \DeclareQuotePunctuation puts the comma and period back inside the quotation
%% marks: only american.lbx calls \uspunctuation, so every other language gets
%% biblatex's default. This is the recipe the biblatex-chicago manual gives in
%% its babel section. \finalandcomma restores the serial comma, which
%% british.lbx kills outright with \let\finalandcomma=\empty — in editor lists
%% and three-author \textcites alike. The guide asks for both unconditionally.
\DefineBibliographyExtras{british}{%
  \DeclareQuotePunctuation{.,}%
  \def\finalandcomma{\addcomma}}
%% Publisher exports routinely carry a `url' that is just the DOI resolver and
%% an `eprint' that is a PDF link, and Chicago prints all three. Where a DOI is
%% present the other two are dropped before biber writes the .bbl: the first
%% \step matches only entries with a doi, and `final' aborts the map for the
%% rest, so genuinely DOI-less entries keep their url and eprint. `urldate' is
%% left alone. Changing this needs a biber rerun, not just LaTeX.
\DeclareSourcemap{
  \maps[datatype=bibtex]{
    \map{
      \step[fieldsource=doi, final]
      \step[fieldset=url, null]
      \step[fieldset=eprint, null]
      \step[fieldset=eprinttype, null]
      \step[fieldset=eprintclass, null]
    }
  }
}
\setlength{\bibhang}{1.4em}
%% biblatex's \bibsetup issues its own \raggedbottom, so the reference list
%% would keep a short bottom while every other page from 2 on is flush.
%% Appending \flushbottom overrides it: both settings are local to \bibsetup,
%% so the last one wins and nothing outside the environment is touched.
%% Appended rather than a \renewcommand of \bibsetup, whose penalties and
%% \biburlsetup are biblatex's business and would go stale as a copy.
%%
%% The give those pages are made up out of is the rubber leading at the top of
%% this file. biblatex's own comment in biblatex.def asks for it between the
%% entries instead (0.5\baselineskip plus 0.5), but that assumes the entry gaps
%% are the only elastic thing on the page; here they are not, and spreading a
%% short page over every line is less visible and what the body pages do. So
%% \bibitemsep is rigid and zero. A page's worth of interline give is only a
%% couple of points, so a reference list can still run out of it and stay
%% short: `Underfull \vbox ... while \output is active', \vbadness being 500.
%% The log gives no page number, but the [n] shipped beside it is the page.
\appto\bibsetup{\flushbottom}
\setlength{\bibitemsep}{0pt}
\renewcommand*{\bibfont}{\fontsize{10}{13.5}\selectfont}
\AtEveryBibitem{\clearlist{location}}
%% Author–date wants a bare year for journal articles, but the guide asks for a
%% month so the record is complete, so it is dropped at the point of printing.
%% Only for `article': elsewhere a date the .bib states is a date CMOS prints,
%% and a blanket clear silently truncated the preprint's "Preprint, arXiv,
%% March 3, 2025" with nothing in the log. (An `article' with an entrysubtype,
%% a magazine or newspaper piece, would also want its full date; the guide
%% reserves the type for journals.)
\AtEveryBibitem{%
  \ifentrytype{article}{%
    \clearfield{month}%
    \clearfield{day}%
  }{}%
}

%% Footnote-side mark: bigger than the ~7pt script size \textsuperscript would
%% pick for 9pt footnote text, and followed by a thin space. biblatex-chicago
%% loads later and installs its own mark by overwriting \@makefntext wholesale,
%% which discards footmisc's \footnotemargin layout — hence its `footmarkoff'
%% option and this wrapper, which reinstates the mark inside footmisc's version. The
%% redefinition must stay local: \@makefnmark is shared with the in-text
%% superscript, and redefining it globally flattens body-text marks.
\let\jmp@fnlayout\@makefntext
\long\def\@makefntext#1{%
  \begingroup
    \def\@makefnmark{%
      \textsuperscript{\fontsize{7.7}{9}\selectfont\@thefnmark}\kern0.25em}%
    \jmp@fnlayout{#1}%
  \endgroup}

%% Separating adjacent footnote marks. footmisc's `multiple' option is inert
%% as soon as hyperref's footnote links are on (the default): the sentinel
%% kern and the \lastkern test live in footmisc's \@footnotemark, and hyperref
%% installs its own \@footnotemark, which calls \@makefnmark directly and
%% never runs them. Load order makes no difference — loaded second, footmisc
%% sees hyperref and puts its version in \H@@footnotemark, which hyperref's
%% \footnote path does not use; loaded first, hyperref overwrites it. Verified
%% with footmisc 7.0b and hyperref 7.01r, on both engines; only
%% hyperfootnotes=false brings the separator back. Adjacency is therefore
%% detected by looking ahead at the next token, the accepted answer at
%% https://tex.stackexchange.com/q/40072 in its optional-argument-safe form
%% from the same thread. `multiple' stays on the
%% \RequirePackage line above because it defines \multfootsep, reused here so
%% there is one source of truth for the separator.
%%
%% \RenewDocumentCommand rather than \renewcommand\footnote[1]: the latter
%% drops the optional argument, making \footnote[9]{x} typeset "9]x" silently.
%% The +m is load-bearing too: a plain m is short, and a blank line inside a
%% footnote then raises "Paragraph ended before \footnote was complete".
\NewCommandCopy{\jmp@footnote}{\footnote}
\RenewDocumentCommand{\footnote}{o+m}{%
  \IfNoValueTF{#1}{\jmp@footnote{#2}}{\jmp@footnote[#1]{#2}}%
  \futurelet\jmp@nextfntoken\jmp@fnsep}
\newcommand{\jmp@fnsep}{%
  \ifx\footnote\jmp@nextfntoken\textsuperscript{\multfootsep}\fi}

%% ---- Small letterspaced sans label ------------------------------------------
\newcommand{\jmplabel}[1]{{\sffamily\bfseries\fontsize{8.1}{10}\selectfont
  \addfontfeature{LetterSpace=14}\MakeUppercase{#1}}}
\newcommand{\jmpmeta}[1]{{\sffamily\fontsize{8.1}{10}\selectfont
  \addfontfeature{LetterSpace=10}\color{jmpinkii}\MakeUppercase{#1}}}
%% Journal name on the title page, echoing the small-caps logo. STIX Two Text
%% carries real small caps, so \scshape on the main face is enough. Deliberately
%% not \MakeUppercase'd: real small caps need mixed-case input to keep the
%% initial capitals taller than the rest.
\newcommand{\jmpjournalname}[1]{{\normalfont\scshape\fontsize{11}{13}\selectfont
  \addfontfeature{LetterSpace=4}#1}}

%% ---- Headings ---------------------------------------------------
\RequirePackage{titlesec}

%% \jmp@sansmath comes last in each heading font, so a heading's mathematics is
%% set in the sans math font (see the Type section). titlesec expands the format
%% inside the group it typesets the heading in, so the math version is scoped
%% to the heading; \mathversion is legal there because the format runs before
%% the title text, outside any math.
\newcommand*{\jmp@sectionfont}{%
  \sffamily\bfseries\fontsize{12.7}{15.5}\selectfont\jmp@sansmath}
\let\jmp@numberlessfont\jmp@sectionfont
%% article's own skips for \section with the stretch cut (see below), through
%% macros so the back-matter blocks can tighten the numberless ones.
\newcommand*{\jmp@sectionbefore}{3.5ex plus .4ex minus .2ex}
\newcommand*{\jmp@sectionafter}{2.3ex plus .1ex}

\titleformat{\section}{\jmp@sectionfont}{\thesection.}{0.4em}{}
%% Unnumbered sections keep the section size and spacing: \section* is the
%% author's, for anything unnumbered that belongs to the argument. The smaller
%% back-matter setting is reached only through the environments below, which is
%% why the font and the two skips go through macros — titlesec expands all
%% three when the heading is typeset, not here.
\titleformat{name=\section,numberless}{\jmp@numberlessfont}{}{0pt}{}
\titlespacing*{name=\section,numberless}{0pt}%
  {\jmp@sectionbefore}{\jmp@sectionafter}
%% \subsection is the same sans face a point smaller, so it takes the same math
%% font. \subsubsection and below are italic STIX Two Text, and keep STIX Two
%% Math with it.
\titleformat{\subsection}{\sffamily\bfseries\fontsize{11}{14.3}\selectfont
  \jmp@sansmath}{\thesubsection.}{0.3em}{}
\titleformat{\subsubsection}{\itshape\fontsize{11}{14.3}\selectfont}{\thesubsubsection.}{0.3em}{}
\titleformat*{\paragraph}{\itshape\fontsize{11}{14.3}\selectfont}
\titleformat*{\subparagraph}{\itshape\fontsize{11}{14.3}\selectfont}

%% Heading skips: article's, with the stretch cut from 1ex to .4ex before the
%% heading and from .2ex to .1ex after it. The natural sizes and the shrink are
%% article's untouched, so nothing moves on a page that comes out full.
%%
%% A consequence of the rubber leading at the top of the file. Before it a
%% heading skip was the only elastic thing on a page of prose and 1ex was the
%% least that could absorb what \flushbottom asked for. Now forty lines carry
%% about 8pt between them, and glue stretches in proportion to what it offers,
%% so at 1ex a heading was still taking nearly half of every shortfall and
%% showing it. At .4ex it takes roughly what ten lines do.
%%
%% Starred, which is what article's negative before-skips mean: no indent after
%% the heading. titlesec read all of these out of article when it loaded, so
%% restating them changes the rubber and nothing else.
%%
%% \paragraph and \subparagraph deliberately keep article's 1ex: they are
%% run-in, and titlesec takes any \titlespacing for a run-in level as a reason
%% to set the heading on a line of its own — starred or not, and with the -1em
%% after-skip that is supposed to encode it. Verified both ways.
\titlespacing*{\section}{0pt}{\jmp@sectionbefore}{\jmp@sectionafter}
\titlespacing*{\subsection}{0pt}{3.25ex plus .4ex minus .2ex}{1.5ex plus .1ex}
\titlespacing*{\subsubsection}{0pt}{3.25ex plus .4ex minus .2ex}{1.5ex plus .1ex}

%% ---- Back matter ------------------------------------------------------------
%% Declarations about the paper rather than parts of it, so they are set apart
%% from the argument. Environments rather than heading commands because the
%% size has to scope over the body text; `jmpbackmatter' is the escape hatch
%% for any further declaration of the same kind (Data availability, say).
%%
%% The heading is a real \section*, which is what carries titlesec's layout,
%% the no-indent-after behaviour and hyperref's anchor. Only the three format
%% macros are swapped, scoped by the environment so a plain \section* elsewhere
%% is untouched — including the one biblatex emits for References, which must
%% stay at the full section size. \small comes after the heading so it reaches
%% the body text only.
%%
%% No inner group around the \section*: \@afterheading suppresses the next
%% indent through a *local* \everypar, and closing a group after the heading
%% restores the old one, indenting the first paragraph whenever that was empty.
\newenvironment{jmpbackmatter}[1]
  {\par
   \renewcommand*{\jmp@numberlessfont}{%
     \sffamily\bfseries\fontsize{10.5}{13}\selectfont\jmp@sansmath}%
   \renewcommand*{\jmp@sectionbefore}{2.2ex plus .4ex minus .2ex}%
   \renewcommand*{\jmp@sectionafter}{0.9ex plus .1ex}%
   \section*{#1}%
   \small\ignorespaces}
  {\par}
\newenvironment{acknowledgments}
  {\jmpbackmatter{\jmp@acktitle}}{\endjmpbackmatter}
\newenvironment{funding}
  {\jmpbackmatter{Funding}}{\endjmpbackmatter}
\newenvironment{conflictsofinterests}
  {\jmpbackmatter{Conflicts of interests}}{\endjmpbackmatter}

%% ---- Metadata ---------------------------------------------------------------
\def\jmp@journal{Journal of Mathematical Philosophy}
\newcommand{\journalname}[1]{\def\jmp@journal{#1}}
\def\jmp@issue{}\newcommand{\issueinfo}[1]{\def\jmp@issue{#1}}
\def\jmp@year{}\newcommand{\pubyear}[1]{\def\jmp@year{#1}}
\def\jmp@doi{}\newcommand{\articledoi}[1]{\def\jmp@doi{#1}}
\def\jmp@copyholders{}\newcommand{\copyrightholders}[1]{\def\jmp@copyholders{#1}}

%% ORCID iD badge. orcidlink draws the mark in TikZ, scaled to the surrounding
%% x-height, and links it to https://orcid.org/<id>, so nothing ships alongside
%% the class and no --shell-escape is needed. Must come after hyperref.
\RequirePackage{orcidlink}

%% Track whether \addauthor has run rather than testing \@author against
%% \@empty: the kernel initialises \@author to \@latex@warning@no@line{No
%% \author given} (latex.ltx:17224), so that test is always false. Every author
%% then took the "append" branch, carrying the warning macro into \@author and
%% prefixing the first author with a stray \\[9pt].
\newif\ifjmp@hasauthor

%% #1 is the optional ORCID iD, empty when not supplied.
\newcommand{\jmp@oneauthor}[4]{%
  {\sffamily\fontsize{12.7}{15.5}\selectfont #2%
    \ifblank{#1}{}{\,\orcidlink{#1}}}\\[1pt]
  {\itshape\fontsize{10.5}{14.3}\selectfont\color{jmpinkii}#3}\\
  {\fontsize{10}{13}\selectfont\color{jmpinkii}\href{mailto:#4}{#4}}}
\newcommand{\addauthor}[4][]{%
  \ifjmp@hasauthor
    \gappto\@author{\\[9pt]\jmp@oneauthor{#1}{#2}{#3}{#4}}%
  \else
    \jmp@hasauthortrue
    \author{\jmp@oneauthor{#1}{#2}{#3}{#4}}%
  \fi}

%% ---- Running heads: page number outer, authors verso / title recto ----------
\RequirePackage{fancyhdr}
\newcommand{\shorttitle}[1]{\def\jmp@shorttitle{#1}}
\newcommand{\shortauthors}[1]{\def\jmp@shortauthors{#1}}
\def\jmp@shorttitle{}\def\jmp@shortauthors{}
\pagestyle{fancy}\fancyhf{}\renewcommand{\headrulewidth}{0pt}
\fancyhead[LE,RO]{\jmpmeta{\thepage}}        % outer: page number
\fancyhead[RE]{\jmpmeta{\jmp@shortauthors}}  % inner: running text
\fancyhead[LO]{\jmpmeta{\jmp@shorttitle}}

%% ---- Title page: left-aligned title block + copyright/DOI footer ------------
%% article's \@maketitle is centred and wraps \@author in tabular[t]{c}, so it
%% is replaced outright. \@author is set as an ordinary paragraph: long
%% affiliations wrap, and the \\[...] gaps in \addauthor keep their stated size
%% instead of being swallowed by the interline glue between tall table rows.
%% \leavevmode opens horizontal mode so \\ is legal; \noindent on each rule
%% keeps \parindent from pushing it past the margin.
\renewcommand{\@maketitle}{%
  %% The title page has no running head, so the masthead would start where
  %% every other page's body does — lower than the running head it stands in
  %% for. Pull it up so the first ink on page 1 lines up with the first ink
  %% elsewhere. \vspace* survives at the top of a page; a plain \vspace would
  %% be discarded.
  %%
  %% \headsep and not \headheight, which is the whole of the arithmetic. The
  %% kernel sets the running head in a \vbox to\headheight with a \vfil above,
  %% so its baseline hangs at \headsep above the text block however tall that
  %% box is — \headheight does not move it at all. \headsep is therefore the
  %% term that keeps masthead and running head in step.
  %%
  %% The 28.35pt is measured: \topskip (11pt, absorbed by the \vspace*'s zero
  %% \hrule) plus the \baselineskip of interline glue that then falls before
  %% the masthead line (14.69pt) plus the running head's ink reach above the
  %% \headsep anchor (~2.7pt). Re-measure if the body leading or the
  %% running-head font changes; the check is that the first ink on pages 1 and
  %% 2 sits at the same height.
  \vspace*{-\dimexpr\headsep+28.35pt\relax}%
  \noindent\jmpjournalname{\jmp@journal}%
  \ifx\jmp@issue\empty\else\;\jmpmeta{\textperiodcentered\;\jmp@issue}\fi
  \par\vspace{4.5pt}\noindent{\color{jmprule}\rule{\textwidth}{0.8pt}}\par\vspace{22pt}%
  \begingroup\parindent\z@\raggedright
    {\sffamily\bfseries\fontsize{20}{24}\selectfont\@title\par}%
    \vspace{27.5pt}%
    {\lineskip.5em\leavevmode\@author\par}%
  \endgroup\vspace{11pt}}

%% Colophon sits in the first page's footer, where it is always placed below
%% the text block and cannot collide with body text. \parbox[b] anchors its
%% last line on the footer baseline so the block grows upward.
%%
%% That baseline is fixed by geometry at (bottom - footskip) above the paper
%% edge and \enlargethispage does not move it — it only shortens the body — so
%% the colophon is lifted by hand. The [0pt][0pt] hides the lift from
%% fancyhdr's footer-height check, which would otherwise warn.
%%
%% \jmpcolophonlift is the single knob for how high the colophon sits. The same
%% length shortens the title page in \maketitle below, which is what stops body
%% text reaching down into the raised block: the two MUST stay equal, hence one
%% length rather than two literals.
\newlength{\jmpcolophonlift}
\setlength{\jmpcolophonlift}{8mm}
\fancypagestyle{jmptitle}{\fancyhf{}\renewcommand{\headrulewidth}{0pt}%
  \fancyfoot[L]{\raisebox{\jmpcolophonlift}[0pt][0pt]{\parbox[b]{\textwidth}{{\color{jmprule}\rule{\textwidth}{0.4pt}}\\[2pt]
    \sffamily\fontsize{8.4}{11.5}\selectfont\color{jmpinkii}%
    \textcopyright{} \jmp@year{} \jmp@copyholders.\par
    \ifx\jmp@doi\empty\else\href{https://doi.org/\jmp@doi}{https://doi.org/\jmp@doi}\fi}}}}
\let\jmp@maketitle\maketitle
%% Shorten the title page by exactly the distance the colophon was raised, so
%% the last line of body text clears it. Keep in step with \jmpcolophonlift.
\renewcommand{\maketitle}{\jmp@maketitle\thispagestyle{jmptitle}%
  \enlargethispage{-\jmpcolophonlift}\jmp@noindentnext}

%% The first paragraph after the title block or the abstract is not indented,
%% like the first after a heading. Only the indent box is dropped: the kernel's
%% \@afterheading would also set \@nobreak, and titlesec then sets a following
%% \section with \ttl@titlespace instead of its before-skip. \everypar is local,
%% so after the abstract it has to be set outside the environment's group.
\newcommand{\jmp@noindentnext}{\everypar{{\setbox\z@\lastbox}\everypar{}}}

%% ---- Abstract ---------------------------------------------------------------
%% No rules: the label alone separates the abstract from the title block. The
%% gap above it is 26.5pt — the 15.5pt here plus the 11pt \@maketitle leaves.
\newenvironment{jmpabstract}{%
  \begingroup
  \vspace{15.5pt}%
  \noindent\jmplabel{Abstract}\par\vspace{6.5pt}%
  \fontsize{10.8}{15.5}\selectfont\noindent\ignorespaces}
  {\par\endgroup\vspace{16.5pt}\aftergroup\jmp@noindentnext}
\let\abstract\jmpabstract \let\endabstract\endjmpabstract

%% Theorem environments are declared in the document preamble, not here: the
%% class loads amsthm and leaves the names to the author. See jmp-article.tex.

%% ---- amssymb / stmaryrd / latexsym names as unicode-math aliases -----------
%% unicode-math defines its symbol commands only at \begin{document}, so the
%% aliases wait for begindocument/end; at class load every target is undefined.
%% The class name is hard-coded because \@currname is empty by then.
\newcommand{\jmp@aliaswarn}[1]{%
  \ClassWarning{jmp}{Alias target \string#1 undefined}}
\newcommand{\jmp@alias}[2]{\ifdefined#2\let#1#2\else\jmp@aliaswarn{#2}\fi}
\newcommand{\jmp@aliasclass}[3]{\ifdefined#3\def#1{#2{#3}}\else\jmp@aliaswarn{#3}\fi}

\AddToHook{begindocument/end}{%
    % ===== amssymb =================================================
    \jmp@alias{\square}{\mdlgwhtsquare}
    \jmp@alias{\blacksquare}{\mdlgblksquare}
    \jmp@alias{\lozenge}{\mdlgwhtlozenge}
    \jmp@aliasclass{\blacklozenge}{\mathord}{\mdlgblklozenge}      % bin->ord
    \jmp@alias{\doteqdot}{\Doteq}
    \jmp@aliasclass{\circlearrowleft}{\mathrel}{\acwopencirclearrow} % ord->rel
    \jmp@aliasclass{\circlearrowright}{\mathrel}{\cwopencirclearrow} % ord->rel
    \jmp@alias{\ntriangleleft}{\nvartriangleleft}
    \jmp@alias{\ntriangleright}{\nvartriangleright}
    \jmp@alias{\npreceq}{\npreccurlyeq}
    \jmp@alias{\nsucceq}{\nsucccurlyeq}
    \jmp@alias{\smallfrown}{\frown}
    \jmp@alias{\smallsmile}{\smile}
    \jmp@alias{\centerdot}{\vysmblkcircle}
    \jmp@alias{\varpropto}{\propto}
    % ===== stmaryrd ================================================
    \jmp@alias{\llbracket}{\lBrack}
    \jmp@alias{\rrbracket}{\rBrack}
    \jmp@alias{\Lbag}{\lbag}
    \jmp@alias{\Rbag}{\rbag}
    \jmp@aliasclass{\boxempty}{\mathbin}{\mdlgwhtsquare}           % ord->bin
    \jmp@alias{\boxslash}{\boxdiag}
    \jmp@alias{\oast}{\circledast}
    \jmp@alias{\ocircle}{\circledcirc}
    \jmp@aliasclass{\varbigcirc}{\mathbin}{\lgwhtcircle}           % ord->bin
    \jmp@aliasclass{\binampersand}{\mathbin}{\mathampersand}       % ord->bin
    \jmp@alias{\bindnasrepma}{\upand}
    \jmp@aliasclass{\fatsemi}{\mathbin}{\zcmp}                     % op ->bin
    % Approximate shapes, not exact stmaryrd equivalents:
    \jmp@aliasclass{\lightning}{\mathord}{\downzigzagarrow}        % rel->ord
    \jmp@aliasclass{\oblong}{\mathbin}{\vrectangle}                % ord->bin
    % ===== latexsym =====
    \jmp@alias{\Box}{\mdlgwhtsquare}
    \jmp@alias{\Diamond}{\mdlgwhtlozenge}
    \jmp@alias{\leadsto}{\rightsquigarrow}
    \jmp@aliasclass{\lhd}{\mathbin}{\vartriangleleft}      % rel -> bin
    \jmp@aliasclass{\rhd}{\mathbin}{\vartriangleright}     % rel -> bin
    \jmp@aliasclass{\unlhd}{\mathbin}{\trianglelefteq}     % rel -> bin
    \jmp@aliasclass{\unrhd}{\mathbin}{\trianglerighteq}    % rel -> bin
}


\endinput
