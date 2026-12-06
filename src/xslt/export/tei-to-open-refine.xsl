<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:xt="https://www.daliboris.cz/ns/xslt/text"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 11, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="context-length" select="30" as="xs:integer" />
 <xsl:param name="base-url" select="'http://localhost:8080/exist/apps/balbin'" as="xs:string" />
 <xsl:param name="file-name" as="xs:string" select="'miscellanea-decas-ii-liber-i-00-07.xml'" />
 
 <xsl:character-map name="whitespace">
  <xsl:output-character character="&#xa0;" string=" "/>
 </xsl:character-map>
 
 <xsl:variable name="types" select="map {
  'persName' : 'person',
  'persName.person' : 'person',
  'persName.noble' : 'noble-house',
  'placeName' : 'place',
  'orgName' : 'organization'
  }"/>
 
 <xsl:variable name="starting-punctuation-regex">^\p{P}</xsl:variable>
 <xsl:variable name="whitespace-punctuation-regex">\s(\p{P})</xsl:variable>
 <xsl:variable name="whitespace-punctuation-regex-replacement">$1</xsl:variable>
 
 <xsl:variable name="file-name-url" select="substring-before($file-name, '.xml')"/>
 
 <xsl:mode on-no-match="shallow-skip"/>
 <xsl:output method="xml" indent="yes" use-character-maps="whitespace" />
 
 <xsl:template match="/">
  <root>
   <noble-houses>
    <xsl:apply-templates select="//tei:persName[@type='noble']">
     <xsl:sort lang="cs" />
    </xsl:apply-templates>
   </noble-houses>
   <persons>
    <xsl:apply-templates select="//tei:persName[@type='person']">
     <xsl:sort lang="cs" />
    </xsl:apply-templates>
   </persons>
   <places>
    <xsl:apply-templates select="//tei:placeName">
     <xsl:sort lang="cs" />
    </xsl:apply-templates>
   </places>
   <organizations>
    <xsl:apply-templates select="//tei:orgName">
     <xsl:sort />
    </xsl:apply-templates>
   </organizations>
  </root>
 </xsl:template>
 
 <xsl:template match="tei:persName | tei:placeName | tei:orgName">
  <xsl:variable name="key" select="string-join((local-name(), @type), '.')"/>
  
  <xsl:variable name="page-id" select="preceding::tei:pb[1]/@xml:id" as="xs:string"/>
  <item>
   <!--<position><xsl:number level="any" /></position>-->
   <order><xsl:value-of select="position()"/></order>
   <id><xsl:value-of select="@xml:id"/></id>
   <!--<page><xsl:value-of select="$page-id"/></page>-->
   <url><xsl:value-of select="concat($base-url, '/', $file-name-url, '?id=', $page-id, '&amp;view=page', '#', @xml:id)"/></url>
   <!--<type><xsl:value-of select="$types?($key)"/></type>-->
   <original><xsl:value-of select="normalize-space()"/></original>
   <context>
    <xsl:apply-templates select="." mode="context" />
    <!-- 
    <xsl:variable name="prev" select="preceding-sibling::*[1]"/>
    <xsl:variable name="next" select="following-sibling::*[1]"/>
    <xsl:value-of select="'…' || substring($prev, max((string-length($prev) - $context-length, 1))) => normalize-space() || ' »' || normalize-space() || '« ' || substring($next, 1, $context-length) => normalize-space() || '…'  "/>
     -->
   </context>
<!--   <normalized><xsl:value-of select="normalize-space()"/></normalized>-->
   <wikidata><xsl:value-of select="normalize-space()"/></wikidata>
   <!-- start version 2.0 -->
   <wikidataID></wikidataID>
   <wikidataURL></wikidataURL>
   <!-- end   version 2.0 -->
   <viaf></viaf>
   <nkcraut></nkcraut>
   <cam></cam>
   <authorities></authorities>
   <bibliography></bibliography>
   <note></note>
   <!-- start version 2.0 -->
   <description></description>
   <register></register>
   <annotation></annotation>
   <identifier></identifier>
   <!-- end   version 2.0 -->
  </item>
 </xsl:template>
 
 <xsl:template match="tei:placeName/tei:orgName | tei:persName/tei:orgName" mode="context">
  <xsl:apply-templates select="parent::*" mode="#current" />
 </xsl:template>
 
 <xsl:template match="tei:persName | tei:placeName | tei:orgName" mode="context">
  <xsl:param name="length" select="50" />
  <xsl:variable name="precedingText"
   select="string-join(preceding-sibling::*[not(self::tei:note)]/string(), '') => normalize-space()" />
  <xsl:variable name="followingText"
   select="string-join(following-sibling::*[not(self::tei:note)]/string(), '') => normalize-space()" />
  
  <xsl:variable name="preceding-tokens" select="preceding-sibling::*[not(self::tei:note)]/tokenize(.)" />
  <xsl:variable name="following-tokens" select="following-sibling::*[not(self::tei:note)]/tokenize(.)" />
  
  <xsl:variable name="prev-temp"
   select="substring($precedingText, string-length($precedingText) - $length)" />
 
  <xsl:variable name="prev" select="if(string-length($precedingText) gt $length) then substring-after($prev-temp, ' ') else $prev-temp"/>
  <xsl:variable name="start" select="if(string-length($precedingText) gt string-length($prev))
   then '… ' else ''"/>
 
<!--  <xsl:variable name="next" select="substring($followingText, 1, $length)" />-->
  <xsl:variable name="next" select="xt:get-text($following-tokens, 50)" />

  <xsl:variable name="following-quote" select="concat('«', if($next = '' or starts-with($next, ' ') or matches($next, $starting-punctuation-regex)) then '' else ' ')"/>
  <xsl:variable name="prev-quote" select="concat(if($prev = '' or ends-with($prev, ' ')) then '' else ' ', '»')"/>

  <xsl:value-of select="$start || $prev || $prev-quote || normalize-space(.) || $following-quote  || $next"/>

  
 </xsl:template>
 
 <xsl:function name="xt:get-text" as="xs:string">
  <xsl:param name="tokens" as="xs:string*" />
  <xsl:param name="max-length" as="xs:integer" />
  
  <xsl:variable name="lengths" select="for-each($tokens, string-length(?))"/>
  <xsl:variable name="sums" select="for $i in 1 to count($lengths) return sum($lengths[position() le $i])"/>
  <xsl:variable name="words" select="for $i in 1 to count($lengths) return if ($sums[$i] le $max-length) then $tokens[$i] else ()"/>
  <xsl:variable name="text" select="string-join($words, ' ') => 
   replace($whitespace-punctuation-regex, $whitespace-punctuation-regex-replacement) => 
   replace('(\])(\w)', '$1 $2') =>
   replace('\s\s+', ' ')"/>
  <xsl:variable name="result" select="if(count($words) gt count($tokens)) then $text else $text || ' …'"/>
  <xsl:value-of select="$result"/>
 </xsl:function>
 
</xsl:stylesheet>