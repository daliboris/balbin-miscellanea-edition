<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map"
 xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs map xd tei"
 version="3.0">

 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2026-11-29</xd:p>
   <xd:p>Builds a conversion table between the entity IDs of an older TEI file of the edition (source, e.g.
    one range of chapters) and a newer one (parameter <xd:i>$target</xd:i>, e.g. all chapters 00–19). The
    IDs are computed from positions (chapter, paragraph, order in the paragraph), so they change whenever
    the numbering of chapters, paragraphs or entities changes.</xd:p>
   <xd:p>Steps: (1) chapters are matched by the Roman numeral at the start of their <xd:i>head</xd:i>;
    (2) blocks (children of a <xd:i>div</xd:i> other than <xd:i>div</xd:i>: <xd:i>p</xd:i>, <xd:i>head</xd:i>, lists, …; notes stay inside their paragraph)
    are aligned within a chapter by their first words, or by the similarity of their words when the start
    changed (merged or split paragraphs); (3) entities (<xd:i>persName</xd:i>, <xd:i>placeName</xd:i>,
    <xd:i>orgName</xd:i> with <xd:i>@xml:id</xd:i>) of the same kind are paired within the aligned block by
    identical text (k-th occurrence to k-th occurrence), then by identical text in a neighbouring block,
    then by similar text (character bigrams) in the block and finally by very similar text in a neighbouring
    block. Every target entity is used at most once.</xd:p>
   <xd:p>Output: <xd:i>bne:id-map</xd:i> with a summary, one <xd:i>bne:entry</xd:i> per mapped entity
    (<xd:i>@old</xd:i>/<xd:i>@old-n</xd:i> → <xd:i>@new</xd:i>/<xd:i>@new-n</xd:i>, where <xd:i>-n</xd:i> is
    the occurrence of a duplicate ID; <xd:i>@method</xd:i>, <xd:i>@similarity</xd:i>, <xd:i>@key</xd:i> of
    the source element) and <xd:i>bne:unmatched</xd:i> for entities without a counterpart.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p><xd:b>Vytvořeno:</xd:b> 2026-11-29</xd:p>
   <xd:p>Vytvoří převodní tabulku mezi identifikátory entit staršího souboru TEI edice (zdroj, např. jeden
    rozsah kapitol) a novějšího souboru (parametr <xd:i>$target</xd:i>, např. všechny kapitoly 00–19).
    Identifikátory se počítají z pozice (kapitola, odstavec, pořadí v odstavci), takže se mění, kdykoli se
    změní číslování kapitol, odstavců nebo entit.</xd:p>
   <xd:p>Postup: (1) kapitoly se párují podle římské číslice na začátku <xd:i>head</xd:i>; (2) bloky
    (děti <xd:i>div</xd:i> kromě <xd:i>div</xd:i>: <xd:i>p</xd:i>, <xd:i>head</xd:i>, seznamy…; poznámky zůstávají součástí svého odstavce) se v kapitole zarovnají
    podle prvních slov, a pokud se začátek změnil (sloučené nebo rozdělené odstavce), podle podobnosti slov;
    (3) entity (<xd:i>persName</xd:i>, <xd:i>placeName</xd:i>, <xd:i>orgName</xd:i> s <xd:i>@xml:id</xd:i>)
    stejného druhu se v zarovnaném bloku párují podle shodného textu (k-tý výskyt s k-tým), pak podle
    shodného textu v sousedním bloku, pak podle podobného textu (znakové bigramy) v bloku a nakonec podle
    velmi podobného textu v sousedním bloku. Každá cílová entita se použije nejvýš jednou.</xd:p>
   <xd:p>Výstup: <xd:i>bne:id-map</xd:i> se souhrnem, jedním <xd:i>bne:entry</xd:i> pro každou namapovanou
    entitu (<xd:i>@old</xd:i>/<xd:i>@old-n</xd:i> → <xd:i>@new</xd:i>/<xd:i>@new-n</xd:i>, kde <xd:i>-n</xd:i>
    je pořadí výskytu duplicitního ID; <xd:i>@method</xd:i>, <xd:i>@similarity</xd:i>, <xd:i>@key</xd:i>
    zdrojového prvku) a <xd:i>bne:unmatched</xd:i> pro entity bez protějšku.</xd:p>
  </xd:desc>
 </xd:doc>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The newer TEI file (target of the mapping).</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Novější soubor TEI (cíl mapování).</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="target" as="document-node()" required="yes" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>How many following blocks are searched for a block with the same first words.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Kolik následujících bloků se prohledá při hledání bloku se stejnými prvními slovy.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="window" as="xs:integer" select="8" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Minimal similarity of words for aligning blocks whose first words differ.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Minimální podobnost slov pro zarovnání bloků, jejichž první slova se liší.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="block-threshold" as="xs:double" select="0.5" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Minimal similarity of the text of entities in the aligned block.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Minimální podobnost textu entit v zarovnaném bloku.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="fuzzy-threshold" as="xs:double" select="0.6" />

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Minimal similarity of the text of entities in a neighbouring block.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Minimální podobnost textu entit v sousedním bloku.</xd:p></xd:desc>
 </xd:doc>
 <xsl:param name="neighbour-threshold" as="xs:double" select="0.8" />

 <xsl:output indent="yes" />

 <xsl:key name="id" match="*[@xml:id]" use="@xml:id" />

 <!-- ===== helper functions ===== -->

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Normalized string value of a node.</xd:p></xd:desc>
  <xd:param name="node">The node.</xd:param>
  <xd:return>Text with normalized whitespace.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Normalizovaná textová hodnota uzlu.</xd:p></xd:desc>
  <xd:param name="node">Uzel.</xd:param>
  <xd:return>Text s normalizovanými bílými znaky.</xd:return>
 </xd:doc>
 <xsl:function name="bne:text" as="xs:string">
  <xsl:param name="node" as="node()?" />
  <xsl:sequence select="normalize-space(translate(string($node), '&#xA0;&#x202F;', '  '))" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Lower-case words of a text.</xd:p></xd:desc>
  <xd:param name="text">The text.</xd:param>
  <xd:return>The words.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Slova textu malými písmeny.</xd:p></xd:desc>
  <xd:param name="text">Text.</xd:param>
  <xd:return>Slova.</xd:return>
 </xd:doc>
 <xsl:function name="bne:words" as="xs:string*">
  <xsl:param name="text" as="xs:string?" />
  <xsl:sequence select="tokenize(lower-case($text), '\W+')[.]" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Chapter key: the Roman numeral at the start of the first <xd:i>head</xd:i>, otherwise
   <xd:i>@type</xd:i> (e.g. dedication), otherwise <xd:i>@xml:id</xd:i>. Chapters are the divs of
   <xd:i>front</xd:i>, <xd:i>body</xd:i> and <xd:i>back</xd:i>.</xd:p></xd:desc>
  <xd:param name="div">The chapter.</xd:param>
  <xd:return>The key.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Klíč kapitoly: římská číslice na začátku prvního <xd:i>head</xd:i>, jinak
   <xd:i>@type</xd:i> (např. dedication), jinak <xd:i>@xml:id</xd:i>. Kapitoly jsou oddíly
   <xd:i>div</xd:i> ve <xd:i>front</xd:i>, <xd:i>body</xd:i> a <xd:i>back</xd:i>.</xd:p></xd:desc>
  <xd:param name="div">Kapitola.</xd:param>
  <xd:return>Klíč.</xd:return>
 </xd:doc>
 <xsl:function name="bne:chapter-key" as="xs:string">
  <xsl:param name="div" as="element(tei:div)" />
  <xsl:variable name="head" select="bne:text($div/tei:head[1])" />
  <xsl:sequence select="if (matches($head, '^[IVXLC]+\.')) then replace($head, '^([IVXLC]+)\..*$', '$1')
   else string(($div/@type, $div/@xml:id)[1])" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Is the element a block, i.e. a child of a <xd:i>div</xd:i> other than a <xd:i>div</xd:i>
   (<xd:i>p</xd:i>, <xd:i>head</xd:i>, list, table, …)? Paragraphs inside notes are not blocks.</xd:p></xd:desc>
  <xd:param name="element">The element.</xd:param>
  <xd:return>True for a block.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Je prvek blok, tj. dítě <xd:i>div</xd:i> jiné než <xd:i>div</xd:i> (<xd:i>p</xd:i>,
   <xd:i>head</xd:i>, seznam, tabulka, …)? Odstavce uvnitř poznámek bloky nejsou.</xd:p></xd:desc>
  <xd:param name="element">Prvek.</xd:param>
  <xd:return>True pro blok.</xd:return>
 </xd:doc>
 <xsl:function name="bne:is-block" as="xs:boolean">
  <xsl:param name="element" as="element()" />
  <xsl:sequence select="exists($element[parent::tei:div][not(self::tei:div)])" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Blocks of a chapter in document order.</xd:p></xd:desc>
  <xd:param name="chapter">The chapter.</xd:param>
  <xd:return>The blocks.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Bloky kapitoly v pořadí dokumentu.</xd:p></xd:desc>
  <xd:param name="chapter">Kapitola.</xd:param>
  <xd:return>Bloky.</xd:return>
 </xd:doc>
 <xsl:function name="bne:blocks" as="element()*">
  <xsl:param name="chapter" as="element(tei:div)?" />
  <xsl:sequence select="$chapter//*[bne:is-block(.)]" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>The block an entity belongs to (its nearest block ancestor).</xd:p></xd:desc>
  <xd:param name="entity">The entity.</xd:param>
  <xd:return>The block.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Blok, do kterého entita patří (nejbližší předek, který je blokem).</xd:p></xd:desc>
  <xd:param name="entity">Entita.</xd:param>
  <xd:return>Blok.</xd:return>
 </xd:doc>
 <xsl:function name="bne:block-of" as="element()?">
  <xsl:param name="entity" as="element()" />
  <xsl:sequence select="$entity/ancestor::*[bne:is-block(.)][1]" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Entities of a chapter.</xd:p></xd:desc>
  <xd:param name="chapter">The chapter.</xd:param>
  <xd:return>The entities in document order.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Entity kapitoly.</xd:p></xd:desc>
  <xd:param name="chapter">Kapitola.</xd:param>
  <xd:return>Entity v pořadí dokumentu.</xd:return>
 </xd:doc>
 <xsl:function name="bne:entities" as="element()*">
  <xsl:param name="chapter" as="element(tei:div)?" />
  <xsl:sequence select="$chapter//(tei:persName | tei:placeName | tei:orgName)[@xml:id]" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Occurrence of an element among the elements with the same <xd:i>@xml:id</xd:i> (1 when the
   ID is unique).</xd:p></xd:desc>
  <xd:param name="element">The element.</xd:param>
  <xd:return>The occurrence.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Pořadí výskytu prvku mezi prvky se stejným <xd:i>@xml:id</xd:i> (1, pokud je ID
   jedinečné).</xd:p></xd:desc>
  <xd:param name="element">Prvek.</xd:param>
  <xd:return>Pořadí výskytu.</xd:return>
 </xd:doc>
 <xsl:function name="bne:occurrence" as="xs:integer">
  <xsl:param name="element" as="element()" />
  <xsl:sequence select="count(key('id', $element/@xml:id, root($element))[. &lt;&lt; $element]) + 1" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Similarity of two blocks: Dice coefficient of their distinct words (first 60 words).</xd:p></xd:desc>
  <xd:param name="a">Words of the first block.</xd:param>
  <xd:param name="b">Words of the second block.</xd:param>
  <xd:return>0 to 1.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Podobnost dvou bloků: Diceův koeficient jejich různých slov (prvních 60 slov).</xd:p></xd:desc>
  <xd:param name="a">Slova prvního bloku.</xd:param>
  <xd:param name="b">Slova druhého bloku.</xd:param>
  <xd:return>0 až 1.</xd:return>
 </xd:doc>
 <xsl:function name="bne:word-similarity" as="xs:double">
  <xsl:param name="a" as="xs:string*" />
  <xsl:param name="b" as="xs:string*" />
  <xsl:variable name="a" select="distinct-values(subsequence($a, 1, 60))" />
  <xsl:variable name="b" select="distinct-values(subsequence($b, 1, 60))" />
  <xsl:sequence select="if (empty($a) or empty($b)) then 0
   else 2 * count($a[. = $b]) div (count($a) + count($b))" />
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Similarity of two short texts (names): Dice coefficient of character bigrams.</xd:p></xd:desc>
  <xd:param name="a">The first text.</xd:param>
  <xd:param name="b">The second text.</xd:param>
  <xd:return>0 to 1.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Podobnost dvou krátkých textů (jmen): Diceův koeficient znakových bigramů.</xd:p></xd:desc>
  <xd:param name="a">První text.</xd:param>
  <xd:param name="b">Druhý text.</xd:param>
  <xd:return>0 až 1.</xd:return>
 </xd:doc>
 <xsl:function name="bne:text-similarity" as="xs:double">
  <xsl:param name="a" as="xs:string" />
  <xsl:param name="b" as="xs:string" />
  <xsl:variable name="a" select="lower-case($a)" />
  <xsl:variable name="b" select="lower-case($b)" />
  <xsl:variable name="ga" select="for $i in 1 to string-length($a) - 1 return substring($a, $i, 2)" />
  <xsl:variable name="gb" select="for $i in 1 to string-length($b) - 1 return substring($b, $i, 2)" />
  <!-- common bigrams as a multiset intersection, so that repeated bigrams are not counted twice -->
  <xsl:variable name="common" select="sum(for $g in distinct-values($ga) return min((count($ga[. eq $g]), count($gb[. eq $g]))))" />
  <xsl:sequence select="if ($a eq $b) then 1 else if (empty($ga) or empty($gb)) then 0
   else 2 * $common div (count($ga) + count($gb))" />
 </xsl:function>

 <!-- ===== main ===== -->

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Maps all chapters of the source and writes the conversion table.</xd:p></xd:desc>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Namapuje všechny kapitoly zdroje a zapíše převodní tabulku.</xd:p></xd:desc>
 </xd:doc>
 <xsl:template match="/">
  <xsl:variable name="target-chapters" select="$target//tei:text/(tei:front | tei:body | tei:back)/tei:div" />
  <xsl:variable name="results" as="element()*">
   <xsl:for-each select="//tei:text/(tei:front | tei:body | tei:back)/tei:div">
    <xsl:variable name="key" select="bne:chapter-key(.)" />
    <xsl:call-template name="map-chapter">
     <xsl:with-param name="key" select="$key" />
     <xsl:with-param name="source-chapter" select="." />
     <xsl:with-param name="target-chapter" select="$target-chapters[bne:chapter-key(.) eq $key][1]" />
    </xsl:call-template>
   </xsl:for-each>
  </xsl:variable>
  <xsl:variable name="entries" select="$results/self::bne:entry" />
  <xsl:variable name="unmatched" select="$results/self::bne:unmatched" />
  <xsl:variable name="chapters" select="$results/self::bne:chapter" />
  <bne:id-map source="{base-uri(/*)}" target="{base-uri($target/*)}">
   <bne:summary
    chapters="{count($chapters)}"
    chapters-without-target="{count($chapters[not(@target)])}"
    blocks="{sum($chapters/@blocks)}"
    blocks-by-start="{sum($chapters/@blocks-by-start)}"
    blocks-by-similarity="{sum($chapters/@blocks-by-similarity)}"
    blocks-unaligned="{sum($chapters/@blocks-unaligned)}"
    entities="{count($entries) + count($unmatched)}"
    mapped="{count($entries)}"
    mapped-by-text="{count($entries[@method = 'text'])}"
    mapped-by-neighbour="{count($entries[@method = 'neighbour'])}"
    mapped-by-fuzzy="{count($entries[@method = 'fuzzy'])}"
    mapped-by-fuzzy-neighbour="{count($entries[@method = 'fuzzy-neighbour'])}"
    unmatched="{count($unmatched)}"
    keyed="{count(($entries, $unmatched)[@key])}"
    keyed-mapped="{count($entries[@key])}"
    keyed-unmatched="{count($unmatched[@key])}" />
   <bne:chapters>
    <xsl:sequence select="$chapters" />
   </bne:chapters>
   <bne:entries>
    <xsl:sequence select="$entries" />
   </bne:entries>
   <bne:unmatched-entities>
    <xsl:sequence select="$unmatched" />
   </bne:unmatched-entities>
  </bne:id-map>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>Maps one chapter: aligns the blocks, then pairs the entities in four passes. Returns a
   <xd:i>bne:chapter</xd:i> with statistics, <xd:i>bne:entry</xd:i> and <xd:i>bne:unmatched</xd:i>
   elements in the order of the source.</xd:p></xd:desc>
  <xd:param name="key">Chapter key (Roman numeral).</xd:param>
  <xd:param name="source-chapter">The chapter in the source.</xd:param>
  <xd:param name="target-chapter">The chapter in the target (empty when missing).</xd:param>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Namapuje jednu kapitolu: zarovná bloky a pak ve čtyřech průchodech spáruje entity. Vrací
   <xd:i>bne:chapter</xd:i> se statistikou, prvky <xd:i>bne:entry</xd:i> a <xd:i>bne:unmatched</xd:i>
   v pořadí zdroje.</xd:p></xd:desc>
  <xd:param name="key">Klíč kapitoly (římská číslice).</xd:param>
  <xd:param name="source-chapter">Kapitola ve zdroji.</xd:param>
  <xd:param name="target-chapter">Kapitola v cíli (prázdná, pokud chybí).</xd:param>
 </xd:doc>
 <xsl:template name="map-chapter">
  <xsl:param name="key" as="xs:string" />
  <xsl:param name="source-chapter" as="element(tei:div)" />
  <xsl:param name="target-chapter" as="element(tei:div)?" />

  <xsl:variable name="sb" select="bne:blocks($source-chapter)" />
  <xsl:variable name="tb" select="bne:blocks($target-chapter)" />
  <xsl:variable name="t-words" select="for $b in $tb return array { bne:words(bne:text($b)) }" as="array(xs:string*)*" />
  <xsl:variable name="t-start" select="for $w in $t-words return string-join(subsequence($w?*, 1, 8), ' ')" />

  <!-- 1) block alignment: source block id -> map {'t': target index or anchor, 'method': ...} -->
  <xsl:variable name="alignment" as="map(xs:string, map(*))">
   <xsl:iterate select="$sb">
    <xsl:param name="j" as="xs:integer" select="1" />
    <xsl:param name="acc" as="map(xs:string, map(*))" select="map {}" />
    <xsl:on-completion select="$acc" />
    <xsl:variable name="words" select="bne:words(bne:text(.))" />
    <xsl:variable name="start" select="string-join(subsequence($words, 1, 8), ' ')" />
    <xsl:variable name="last" select="min((count($tb), $j + $window))" />
    <xsl:variable name="by-start" select="(for $k in $j to $last return $k[$start ne '' and $t-start[$k] eq $start])[1]" />
    <xsl:variable name="scores" select="if (exists($by-start)) then () else
     for $k in max((1, $j - 1)) to $last return bne:word-similarity($words, $t-words[$k]?*)" />
    <xsl:variable name="best" select="if (exists($scores) and max($scores) ge $block-threshold)
     then max((1, $j - 1)) + index-of($scores, max($scores))[1] - 1 else ()" />
    <xsl:variable name="k" select="($by-start, $best)[1]" />
    <xsl:next-iteration>
     <xsl:with-param name="j" select="if (exists($k)) then max(($j, $k + 1)) else $j" />
     <xsl:with-param name="acc" select="map:put($acc, generate-id(.), map {
      't' : ($k, $j)[1],
      'method' : if (exists($by-start)) then 'start' else if (exists($best)) then 'similarity' else 'none' })" />
    </xsl:next-iteration>
   </xsl:iterate>
  </xsl:variable>

  <!-- target entities by index of their block -->
  <xsl:variable name="t-block-index" select="map:merge(for $k in 1 to count($tb) return map { generate-id($tb[$k]) : $k })" />
  <xsl:variable name="t-entities" select="bne:entities($target-chapter)" />
  <xsl:variable name="t-by-block" as="map(xs:integer, element()*)">
   <xsl:map>
    <xsl:for-each-group select="$t-entities" group-by="$t-block-index(generate-id(bne:block-of(.)))">
     <xsl:map-entry key="current-grouping-key()" select="current-group()" />
    </xsl:for-each-group>
   </xsl:map>
  </xsl:variable>

  <xsl:variable name="s-entities" select="bne:entities($source-chapter)" />
  <xsl:variable name="context" select="map { 'alignment' : $alignment, 't-by-block' : $t-by-block }" />

  <!-- 2) entity passes -->
  <xsl:variable name="pass-1" select="bne:pass($s-entities, (), 'text', $context)" />
  <xsl:variable name="pass-2" select="bne:pass($s-entities[not(generate-id() = $pass-1/@s)], $pass-1/@t, 'neighbour', $context)" />
  <xsl:variable name="done-2" select="($pass-1, $pass-2)" />
  <xsl:variable name="pass-3" select="bne:pass($s-entities[not(generate-id() = $done-2/@s)], $done-2/@t, 'fuzzy', $context)" />
  <xsl:variable name="done-3" select="($done-2, $pass-3)" />
  <xsl:variable name="pass-4" select="bne:pass($s-entities[not(generate-id() = $done-3/@s)], $done-3/@t, 'fuzzy-neighbour', $context)" />
  <xsl:variable name="pairs" select="($done-3, $pass-4)" />
  <xsl:variable name="pair-by-source" select="map:merge(for $p in $pairs return map { string($p/@s) : $p })" />

  <xsl:variable name="methods" select="for $b in $sb return $alignment(generate-id($b))?method" />
  <bne:chapter id="{$key}" source="{$source-chapter/@xml:id}">
   <xsl:if test="$target-chapter">
    <xsl:attribute name="target" select="$target-chapter/@xml:id" />
   </xsl:if>
   <xsl:attribute name="blocks" select="count($sb)" />
   <xsl:attribute name="target-blocks" select="count($tb)" />
   <xsl:attribute name="blocks-by-start" select="count($methods[. = 'start'])" />
   <xsl:attribute name="blocks-by-similarity" select="count($methods[. = 'similarity'])" />
   <xsl:attribute name="blocks-unaligned" select="count($methods[. = 'none'])" />
   <xsl:attribute name="blocks-moved" select="count(for $i in 1 to count($sb) return
    $i[$alignment(generate-id($sb[$i]))?method ne 'none' and $alignment(generate-id($sb[$i]))?t ne $i])" />
  </bne:chapter>

  <xsl:for-each select="$s-entities">
   <xsl:variable name="pair" select="$pair-by-source(generate-id(.))" />
   <xsl:choose>
    <xsl:when test="exists($pair)">
     <xsl:variable name="t" select="$t-entities[generate-id() eq $pair/@t]" />
     <bne:entry old="{@xml:id}" old-n="{bne:occurrence(.)}" new="{$t/@xml:id}" new-n="{bne:occurrence($t)}"
      element="{local-name()}" chapter="{$key}" method="{$pair/@method}">
      <xsl:if test="$pair/@similarity">
       <xsl:attribute name="similarity" select="$pair/@similarity" />
      </xsl:if>
      <xsl:copy-of select="@key" />
      <xsl:attribute name="text" select="bne:text(.)" />
      <xsl:if test="bne:text($t) ne bne:text(.)">
       <xsl:attribute name="new-text" select="bne:text($t)" />
      </xsl:if>
     </bne:entry>
    </xsl:when>
    <xsl:otherwise>
     <bne:unmatched old="{@xml:id}" old-n="{bne:occurrence(.)}" element="{local-name()}" chapter="{$key}">
      <xsl:copy-of select="@key" />
      <xsl:attribute name="text" select="bne:text(.)" />
      <xsl:attribute name="block" select="string-join(subsequence(bne:words(bne:text(bne:block-of(.))), 1, 12), ' ')" />
     </bne:unmatched>
    </xsl:otherwise>
   </xsl:choose>
  </xsl:for-each>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc><xd:p>One pass of pairing entities. Candidates are target entities of the same element that are
   not used yet: in the aligned block (methods <xd:i>text</xd:i>, <xd:i>fuzzy</xd:i>) or in the blocks next to
   it (<xd:i>neighbour</xd:i>, <xd:i>fuzzy-neighbour</xd:i>; for a block that could not be aligned, the blocks
   around the position where it would be). Text methods take the first candidate with identical text, fuzzy
   methods the most similar candidate above the threshold.</xd:p></xd:desc>
  <xd:param name="entities">Source entities still unpaired, in document order.</xd:param>
  <xd:param name="used">Generated IDs of target entities already paired.</xd:param>
  <xd:param name="method">text, neighbour, fuzzy or fuzzy-neighbour.</xd:param>
  <xd:param name="context">Map with the block alignment and the target entities by block.</xd:param>
  <xd:return>Pairs <xd:i>bne:pair</xd:i> with <xd:i>@s</xd:i>, <xd:i>@t</xd:i> (generated IDs),
   <xd:i>@method</xd:i> and <xd:i>@similarity</xd:i>.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc><xd:p>Jeden průchod párování entit. Kandidáti jsou dosud nepoužité cílové entity stejného prvku:
   v zarovnaném bloku (metody <xd:i>text</xd:i>, <xd:i>fuzzy</xd:i>) nebo v blocích vedle něj
   (<xd:i>neighbour</xd:i>, <xd:i>fuzzy-neighbour</xd:i>; u bloku, který nešlo zarovnat, bloky kolem místa,
   kde by byl). Textové metody berou prvního kandidáta se shodným textem, fuzzy metody nejpodobnějšího
   kandidáta nad prahem.</xd:p></xd:desc>
  <xd:param name="entities">Dosud nespárované zdrojové entity v pořadí dokumentu.</xd:param>
  <xd:param name="used">Vygenerovaná ID už spárovaných cílových entit.</xd:param>
  <xd:param name="method">text, neighbour, fuzzy nebo fuzzy-neighbour.</xd:param>
  <xd:param name="context">Mapa se zarovnáním bloků a cílovými entitami podle bloků.</xd:param>
  <xd:return>Páry <xd:i>bne:pair</xd:i> s <xd:i>@s</xd:i>, <xd:i>@t</xd:i> (vygenerovaná ID),
   <xd:i>@method</xd:i> a <xd:i>@similarity</xd:i>.</xd:return>
 </xd:doc>
 <xsl:function name="bne:pass" as="element(bne:pair)*">
  <xsl:param name="entities" as="element()*" />
  <xsl:param name="used" as="xs:string*" />
  <xsl:param name="method" as="xs:string" />
  <xsl:param name="context" as="map(*)" />
  <xsl:iterate select="$entities">
   <xsl:param name="used" as="map(xs:string, xs:boolean)" select="map:merge(for $u in $used return map { $u : true() })" />
   <xsl:variable name="block" select="bne:block-of(.)" />
   <xsl:variable name="aligned" select="if ($block) then $context?alignment(generate-id($block)) else ()" />
   <xsl:variable name="t" select="$aligned?t" as="xs:integer?" />
   <xsl:variable name="indexes" select="if (empty($t)) then ()
    else if ($method = ('text', 'fuzzy')) then ($t[$aligned?method ne 'none'])
    else if ($aligned?method eq 'none') then ($t - 1, $t)
    else ($t - 1, $t + 1)" />
   <xsl:variable name="name" select="local-name()" />
   <xsl:variable name="candidates" select="(for $k in $indexes return $context?t-by-block($k))
    [local-name() eq $name][not(map:contains($used, generate-id()))]" />
   <xsl:variable name="text" select="bne:text(.)" />
   <xsl:variable name="found" as="map(*)?">
    <xsl:choose>
     <xsl:when test="$method = ('text', 'neighbour')">
      <xsl:sequence select="$candidates[bne:text(.) eq $text][1] ! map { 'e' : ., 's' : 1 }" />
     </xsl:when>
     <xsl:otherwise>
      <xsl:variable name="threshold" select="if ($method eq 'fuzzy') then $fuzzy-threshold else $neighbour-threshold" />
      <xsl:variable name="scored" select="for $c in $candidates return map { 'e' : $c, 's' : bne:text-similarity($text, bne:text($c)) }" />
      <xsl:variable name="max" select="max($scored ! ?s)" />
      <xsl:sequence select="if (exists($max) and $max ge $threshold) then $scored[?s eq $max][1] else ()" />
     </xsl:otherwise>
    </xsl:choose>
   </xsl:variable>
   <xsl:if test="exists($found)">
    <bne:pair s="{generate-id(.)}" t="{generate-id($found?e)}" method="{$method}">
     <xsl:if test="$method = ('fuzzy', 'fuzzy-neighbour')">
      <xsl:attribute name="similarity" select="format-number($found?s, '0.00')" />
     </xsl:if>
    </bne:pair>
   </xsl:if>
   <xsl:next-iteration>
    <xsl:with-param name="used" select="if (exists($found)) then map:put($used, generate-id($found?e), true()) else $used" />
   </xsl:next-iteration>
  </xsl:iterate>
 </xsl:function>

</xsl:stylesheet>
