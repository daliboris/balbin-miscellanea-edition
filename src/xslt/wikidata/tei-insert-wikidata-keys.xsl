<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs xd tei bne"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29 (replaces <xd:i>tei-add-key-to-id.xsl</xd:i>)</xd:p>
   <xd:p>Adds <xd:i>@key</xd:i> to the elements of a TEI edition annotated in OpenRefine and writes a report of
    the matching as a secondary result document. The key is <xd:i>wikidata-Q…</xd:i> for rows with a WikidataID
    and a local key (<xd:i>balbin-…</xd:i>, see <xd:i>open-refine-assign-local-keys.xsl</xd:i>) for the
    others.</xd:p>
   <xd:p>Each item (a row of an OpenRefine export, see <xd:i>open-refine-json-to-items.xsl</xd:i>) is matched to
    the elements whose <xd:i>@xml:id</xd:i> equals its ID. When the ID occurs more than once in the edition,
    the candidates are narrowed down step by step: by the text of the element (column Originál), by the page
    (preceding <xd:i>tei:pb</xd:i>, column Edice) and by the words around the element (column Kontext). An item
    is assigned only when exactly one candidate remains; an element claimed by items with different keys gets
    no key (conflict). Rows repeated with the same ID, key, text and context are counted once.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29 (nahrazuje <xd:i>tei-add-key-to-id.xsl</xd:i>)</xd:p>
   <xd:p>Přidá <xd:i>@key</xd:i> prvkům edice TEI anotovaným v OpenRefine a jako vedlejší výsledný dokument
    zapíše report párování. Klíč je <xd:i>wikidata-Q…</xd:i> u řádků s WikidataID a lokální klíč
    (<xd:i>balbin-…</xd:i>, viz <xd:i>open-refine-assign-local-keys.xsl</xd:i>) u ostatních.</xd:p>
   <xd:p>Každá položka (řádek exportu z OpenRefine, viz <xd:i>open-refine-json-to-items.xsl</xd:i>) se páruje
    s prvky, jejichž <xd:i>@xml:id</xd:i> odpovídá jejímu ID. Pokud se ID v edici vyskytuje vícekrát, kandidáti
    se postupně zužují: podle textu prvku (sloupec Originál), podle strany (předcházející <xd:i>tei:pb</xd:i>,
    sloupec Edice) a podle slov kolem prvku (sloupec Kontext). Položka se přiřadí, jen když zbude právě jeden
    kandidát; prvek, který si nárokují položky s různými klíči, klíč nedostane (konflikt). Řádky opakované se
    stejným ID, klíčem, textem i kontextem se počítají jednou.</xd:p>
  </xd:desc>
 </xd:doc>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The items: a <xd:i>bne:items</xd:i> element with <xd:i>bne:export/bne:item</xd:i>.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Položky: prvek <xd:i>bne:items</xd:i> s <xd:i>bne:export/bne:item</xd:i>.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="items" as="element(bne:items)" required="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Range of chapters: only the exports with this <xd:i>@range</xd:i> are used; empty = all
   exports.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Rozsah kapitol: použijí se jen exporty s tímto <xd:i>@range</xd:i>; prázdný = všechny
   exporty.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="range" as="xs:string?" select="()" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Prefix of the local keys.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Předpona lokálních klíčů.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="local-key-prefix" as="xs:string" select="'balbin-'" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>When true, existing <xd:i>@key</xd:i> attributes starting with <xd:i>wikidata-</xd:i> or
   <xd:i>$local-key-prefix</xd:i> are removed before the new keys are added, so the result reflects only the
   current exports.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Pokud je true, odstraní se před přidáním nových klíčů stávající atributy <xd:i>@key</xd:i>
   začínající <xd:i>wikidata-</xd:i> nebo <xd:i>$local-key-prefix</xd:i>, takže výsledek odráží jen aktuální
   exporty.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="replace-existing-keys" as="xs:boolean" select="true()" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>URI of the report (secondary result document).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>URI reportu (vedlejšího výsledného dokumentu).</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="report-uri" as="xs:string" select="'report.xml'" />

 <xsl:mode on-no-match="shallow-copy" />

 <xsl:key name="id" match="*[@xml:id]" use="@xml:id" />
 <xsl:key name="assignment" match="bne:match[@status = 'matched']" use="@target" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The edition (document node of the source).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Edice (uzel dokumentu na vstupu).</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="edition" select="/" as="document-node()" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The exports of the range.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Exporty daného rozsahu.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="exports" select="$items/bne:export[empty($range) or $range eq '' or @range = $range]"
  as="element(bne:export)*" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Items with an ID and a key (Wikidata or local), repeated rows removed.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Položky s ID a klíčem (z Wikidat nebo lokálním), bez opakovaných řádků.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="unique-items" as="element(bne:item)*">
  <xsl:for-each-group select="$exports/bne:item[@id ne ''][@key ne '']"
   group-by="string-join((@id, @key, normalize-space(@original), normalize-space(@context)), '|')">
   <xsl:sequence select="current-group()[1]" />
  </xsl:for-each-group>
 </xsl:variable>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Result of matching each unique item, before conflicts are resolved.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Výsledek párování jednotlivých položek před vyřešením konfliktů.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="raw-matches" as="element(bne:match)*">
  <xsl:apply-templates select="$unique-items" mode="match" />
 </xsl:variable>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Final matches: elements claimed by items with different keys are marked as conflicts.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Konečné výsledky párování: prvky, které si nárokují položky s různými klíči, jsou označeny jako
   konflikt.</xd:p></xd:desc>
 </xd:doc>
 <xsl:variable name="matches" as="document-node()">
  <xsl:document>
   <bne:matches>
    <xsl:for-each select="$raw-matches">
     <xsl:variable name="target" select="@target" />
     <xsl:choose>
      <xsl:when test="@status = 'matched'
       and count(distinct-values($raw-matches[@status = 'matched'][@target = $target]/@key)) gt 1">
       <xsl:copy>
        <xsl:copy-of select="@* except @status" />
        <xsl:attribute name="status" select="'conflict'" />
        <xsl:copy-of select="node()" />
       </xsl:copy>
      </xsl:when>
      <xsl:otherwise>
       <xsl:sequence select="." />
      </xsl:otherwise>
     </xsl:choose>
    </xsl:for-each>
   </bne:matches>
  </xsl:document>
 </xsl:variable>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Normalizes a text for comparison (whitespace, non-breaking spaces).</xd:p></xd:desc>
  <xd:param name="text">The text.</xd:param>
  <xd:return>The normalized text.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Normalizuje text pro porovnání (bílé znaky, nezlomitelné mezery).</xd:p></xd:desc>
  <xd:param name="text">Text.</xd:param>
  <xd:return>Normalizovaný text.</xd:return>
 </xd:doc>
 <xsl:function name="bne:norm" as="xs:string">
  <xsl:param name="text" as="xs:string?" />
  <xsl:sequence select="normalize-space(translate($text, '&#xA0;&#x202F;', '  '))" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Splits a text into lower-case words longer than one character.</xd:p></xd:desc>
  <xd:param name="text">The text.</xd:param>
  <xd:return>The words.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Rozdělí text na slova delší než jeden znak, převedená na malá písmena.</xd:p></xd:desc>
  <xd:param name="text">Text.</xd:param>
  <xd:return>Slova.</xd:return>
 </xd:doc>
 <xsl:function name="bne:words" as="xs:string*">
  <xsl:param name="text" as="xs:string?" />
  <xsl:sequence select="tokenize(lower-case($text), '\W+')[string-length(.) gt 1]" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Scores how well the words around an element agree with the context of an OpenRefine row
   (<xd:i>… before »form« after …</xd:i>): the number of the last six words before and the first six words
   after the form that occur among the twelve words before, resp. after, the element.</xd:p></xd:desc>
  <xd:param name="element">The candidate element.</xd:param>
  <xd:param name="context">The column Kontext.</xd:param>
  <xd:return>The score (0 = no agreement).</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Ohodnotí, nakolik slova kolem prvku odpovídají kontextu řádku z OpenRefine
   (<xd:i>… před »podoba« za …</xd:i>): počet z posledních šesti slov před podobou a prvních šesti slov za ní,
   které se vyskytují mezi dvanácti slovy před prvkem, resp. za ním.</xd:p></xd:desc>
  <xd:param name="element">Kandidátní prvek.</xd:param>
  <xd:param name="context">Sloupec Kontext.</xd:param>
  <xd:return>Skóre (0 = žádná shoda).</xd:return>
 </xd:doc>
 <xsl:function name="bne:context-score" as="xs:integer">
  <xsl:param name="element" as="element()" />
  <xsl:param name="context" as="xs:string?" />
  <xsl:variable name="before" select="bne:words(substring-before($context, '»'))" />
  <xsl:variable name="after" select="bne:words(substring-after($context, '«'))" />
  <xsl:variable name="before" select="subsequence($before, count($before) - 5)" />
  <xsl:variable name="after" select="subsequence($after, 1, 6)" />
  <!-- on the reverse axis the positional predicate selects the nearest text nodes -->
  <xsl:variable name="text-before" select="bne:words(string-join($element/preceding::text()[position() le 20], ' '))" />
  <xsl:variable name="text-after" select="bne:words(string-join($element/following::text()[position() le 20], ' '))" />
  <xsl:variable name="text-before" select="subsequence($text-before, count($text-before) - 11)" />
  <xsl:variable name="text-after" select="subsequence($text-after, 1, 12)" />
  <xsl:sequence select="count($before[. = $text-before]) + count($after[. = $text-after])" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Matches one item to an element of the edition; returns <xd:i>bne:match</xd:i> with
   <xd:i>@status</xd:i> (matched, not-found, ambiguous), <xd:i>@method</xd:i> (id, text, page, context),
   <xd:i>@target</xd:i> (generated ID of the element) and, when the match is not unique, the candidates.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Spáruje jednu položku s prvkem edice; vrací <xd:i>bne:match</xd:i> s <xd:i>@status</xd:i>
   (matched, not-found, ambiguous), <xd:i>@method</xd:i> (id, text, page, context), <xd:i>@target</xd:i>
   (vygenerované ID prvku) a v případě nejednoznačnosti kandidáty.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="bne:item" mode="match">
  <xsl:variable name="item" select="." />
  <xsl:variable name="original" select="bne:norm(@original)" />
  <xsl:variable name="c-id" select="key('id', @id, $edition)" />
  <xsl:variable name="c-text" select="if (count($c-id) gt 1) then $c-id[bne:norm(string(.)) eq $original] else ()" />
  <xsl:variable name="s-text" select="if (exists($c-text)) then $c-text else $c-id" />
  <xsl:variable name="c-page" select="if (count($s-text) gt 1 and @page ne '')
   then $s-text[preceding::tei:pb[1]/@xml:id = $item/@page] else ()" />
  <xsl:variable name="s-page" select="if (exists($c-page)) then $c-page else $s-text" />
  <xsl:variable name="scores" select="if (count($s-page) gt 1 and @context ne '')
   then (for $c in $s-page return bne:context-score($c, $item/@context)) else ()" />
  <xsl:variable name="c-context" select="if (exists($scores) and max($scores) gt 0
   and count($scores[. = max($scores)]) = 1) then $s-page[index-of($scores, max($scores))] else ()" />
  <xsl:variable name="final" select="if (exists($c-context)) then $c-context else $s-page" />
  <bne:match file="{../@file}">
   <xsl:copy-of select="@row, @id, @wikidata, @key, @local, @label, @original, @page" />
   <xsl:attribute name="status" select="if (empty($final)) then 'not-found'
    else if (count($final) gt 1) then 'ambiguous' else 'matched'" />
   <xsl:if test="count($final) eq 1">
    <xsl:attribute name="method" select="if (count($c-id) eq 1) then 'id'
     else if (count($c-text) eq 1) then 'text' else if (count($c-page) eq 1) then 'page' else 'context'" />
    <xsl:attribute name="target" select="generate-id($final)" />
    <xsl:attribute name="text" select="bne:norm(string($final))" />
    <xsl:if test="bne:norm(string($final)) ne $original">
     <xsl:attribute name="text-differs" select="true()" />
    </xsl:if>
   </xsl:if>
   <xsl:if test="count($c-id) gt 1">
    <xsl:attribute name="candidates" select="count($c-id)" />
   </xsl:if>
   <xsl:if test="count($final) gt 1">
    <xsl:copy-of select="@context" />
    <xsl:for-each select="$final">
     <bne:candidate text="{bne:norm(string(.))}" page="{preceding::tei:pb[1]/@xml:id}" />
    </xsl:for-each>
   </xsl:if>
  </bne:match>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Copies the edition and writes the report.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Zkopíruje edici a zapíše report.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/">
  <xsl:apply-templates />
  <xsl:result-document href="{$report-uri}" indent="yes">
   <xsl:call-template name="report" />
  </xsl:result-document>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Element with <xd:i>@xml:id</xd:i>: adds the assigned key, removes an old Wikidata or local key
   if <xd:i>$replace-existing-keys</xd:i> is true.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Prvek s <xd:i>@xml:id</xd:i>: přidá přiřazený klíč a odstraní starý klíč z Wikidat nebo lokální
   klíč, pokud je <xd:i>$replace-existing-keys</xd:i> true.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="*[@xml:id]">
  <xsl:variable name="match" select="key('assignment', generate-id(), $matches)[1]" />
  <xsl:copy>
   <xsl:copy-of select="if ($replace-existing-keys)
    then @* except @key[starts-with(., 'wikidata-') or starts-with(., $local-key-prefix)] else @*" />
   <xsl:if test="$match">
    <xsl:attribute name="key" select="$match/@key" />
   </xsl:if>
   <xsl:apply-templates />
  </xsl:copy>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The report: summary, exports, and the lists of matched, not found, ambiguous and conflicting
   items and of items matched to an element with a different text.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Report: souhrn, exporty a seznamy spárovaných, nenalezených, nejednoznačných a konfliktních
   položek a položek spárovaných s prvkem s jiným textem.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template name="report">
  <xsl:variable name="m" select="$matches/bne:matches/bne:match" />
  <xsl:variable name="matched" select="$m[@status = 'matched']" />
  <xsl:variable name="ids" select="$edition//*[@xml:id]/@xml:id" />
  <bne:report source="{base-uri($edition/*)}">
   <bne:summary
    exports="{count($exports)}"
    rows="{count($exports/bne:item)}"
    rows-with-wikidata="{count($exports/bne:item[@id ne ''][@wikidata ne ''])}"
    rows-with-local-key="{count($exports/bne:item[@id ne ''][@local = 'true'][@key ne ''])}"
    unique-items="{count($unique-items)}"
    matched="{count($matched)}"
    matched-wikidata="{count($matched[not(@local = 'true')])}"
    matched-local="{count($matched[@local = 'true'])}"
    matched-by-id="{count($matched[@method = 'id'])}"
    matched-by-text="{count($matched[@method = 'text'])}"
    matched-by-page="{count($matched[@method = 'page'])}"
    matched-by-context="{count($matched[@method = 'context'])}"
    text-differs="{count($matched[@text-differs])}"
    not-found="{count($m[@status = 'not-found'])}"
    ambiguous="{count($m[@status = 'ambiguous'])}"
    conflicts="{count($m[@status = 'conflict'])}"
    elements-keyed="{count(distinct-values($matched/@target))}"
    local-keys="{count(distinct-values($matched[@local = 'true']/@key))}"
    duplicate-ids="{count(distinct-values($ids[count(key('id', ., $edition)) gt 1]))}"
    />
   <bne:exports>
    <xsl:for-each select="$exports">
     <bne:export file="{@file}" rows="{@rows}" rows-with-wikidata="{count(bne:item[@id ne ''][@wikidata ne ''])}"
      rows-with-local-key="{count(bne:item[@id ne ''][@local = 'true'][@key ne ''])}"
      matched="{count($matched[@file = current()/@file])}" />
    </xsl:for-each>
   </bne:exports>
   <bne:not-found>
    <xsl:sequence select="$m[@status = 'not-found']" />
   </bne:not-found>
   <bne:ambiguous>
    <xsl:sequence select="$m[@status = 'ambiguous']" />
   </bne:ambiguous>
   <bne:conflicts>
    <xsl:sequence select="$m[@status = 'conflict']" />
   </bne:conflicts>
   <bne:text-differs>
    <xsl:sequence select="$matched[@text-differs]" />
   </bne:text-differs>
   <bne:matched>
    <xsl:for-each select="$matched">
     <xsl:copy>
      <xsl:copy-of select="@* except (@target, @text-differs)" />
     </xsl:copy>
    </xsl:for-each>
   </bne:matched>
  </bne:report>
 </xsl:template>

</xsl:stylesheet>
