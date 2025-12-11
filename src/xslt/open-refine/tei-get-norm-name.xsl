<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map" 
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns:xtf="https://www.daliboris.cz/xslt/functions/text"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">

 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> 2025-06-19</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output indent="yes" />
 
 <xsl:template match="tei:s">
  <xsl:variable name="prep" select="tei:w[@pos='ADP'][1]"/>
  <xsl:variable name="orig" select="string-join(tei:w | tei:pc, ' ') ! replace(., '\s(\p{P})', '$1')"/>
  <xsl:variable name="parts" as="xs:string*">
   <xsl:choose>
    <xsl:when test="exists($prep)">
     <xsl:sequence>
      <xsl:apply-templates select="$prep/preceding-sibling::*" mode="value" />
<!--      <xsl:value-of select="$prep/preceding-sibling::*/@lemma"/>-->
      <xsl:value-of select="$prep/string()"/>
      <xsl:value-of select="$prep/following-sibling::*/string()"/>
     </xsl:sequence>
    </xsl:when>
    <xsl:otherwise>
     <xsl:sequence>
      <xsl:apply-templates select="*" mode="value" />
      <!--<xsl:value-of select="*/@lemma"/>-->
     </xsl:sequence>
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="norm" select="string-join($parts, ' ') ! replace(., '\s(\p{P})', '$1')"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="orig" select="$orig" />
   <xsl:attribute name="norm" select="$norm" />
   <xsl:copy-of select="*" />
  </xsl:copy>
 </xsl:template>
 
 <xsl:variable name="fixes" select="map {
  'arcivévody' : 'arcivévoda',
  'Adamovo' : 'Adam', 
  'Bořivojův' : 'Bořivoj',
  'Bucelinův' : 'Bucelinus',
  'Čecha' : 'Čech',
  'Čechův' : 'Čech',
  'Čechova' : 'Čech',
  'Hedviku' : 'Hedvika',
  'Helenu' : 'Helena',
  'Marcomirovo' : 'Marcomir', 
  'Mladšího': 'Mladší',
  'Noemovi' : 'Noe', 
  'Polyxenu' : 'Polyxena',
  'Přemyslovi' : 'Přemysl',
  'Přemyslovy' : 'Přemysl',
  'Schikfusiových' : 'Schikfusius',
  'vévody' : 'vévoda', 
  'Veleslavínova' : 'Veleslavín', 
  'Zikmundova' : 'Zikmund',
  
  'Frankách' : 'Franky',
  'Pučerech' : 'Pučery',
  'Říma' : 'Řím',
  'Stadic' : 'Stadice',
  'v Praze' : 'Praha',
  'Nového' : 'Nové',
  'Poďousech' : 'Poďousy',
  'Polském' : 'Polské'
  
  }"/>

 <xsl:variable name="keep" select="('Bohunka', 'Mladší', 'Jenovéfa', 'Jeroným', 'Voršila', 'vévody')"/>

 <xsl:variable name="fix-keys" select="map:keys($fixes)"/>

 <xsl:template match="tei:w" mode="value" as="xs:string">
  <xsl:variable name="root" select="."/>
  <xsl:variable name="lemma" select="@lemma"/>
  <xsl:variable name="text">
   <xsl:choose>
    <xsl:when test="$root[. = $fix-keys]">
     <xsl:value-of select="$fixes?(.)"/>
    </xsl:when>
    <xsl:when test="$root[. = $keep]">
     <xsl:value-of select="string()"/>
    </xsl:when>
    <xsl:when test="$root/@msd[contains(.,'Abbr=Yes')]">
     <xsl:value-of select="string()"/>
    </xsl:when>
    <xsl:when test="$root/@msd[contains(.,'Degree=Cmp')]">
     <xsl:value-of select="string()"/>
    </xsl:when>
    <xsl:when test="$root/@msd[contains(., 'Case=Nom')][contains(., 'Gender=Fem')][. = $lemma]">
     <xsl:value-of select="string()"/>
    </xsl:when>
    <xsl:when test="exists($root/parent::*/(tei:w except $root)[@msd[contains(., 'Case=Nom')][contains(., 'Gender=Fem')]])">
     <xsl:value-of select="string()"/>
    </xsl:when>
    <xsl:otherwise>
     <xsl:value-of select="@lemma"/>
    </xsl:otherwise>
   </xsl:choose>   
  </xsl:variable>
  
  <xsl:choose>
   <xsl:when test="matches($root, '^\p{Lu}') and matches($text, '^\p{Ll}')">
    <xsl:value-of select="xtf:first-upper-case($text)"/>
   </xsl:when>
   <xsl:otherwise>
    <xsl:value-of select="$text"/>
   </xsl:otherwise>
  </xsl:choose>
  
 </xsl:template>
 
 <xsl:function name="xtf:first-upper-case">
  <xsl:param name="text" as="xs:string"/>
  <xsl:value-of select="substring($text, 1 ,1) => upper-case() || substring($text, 2)"/>
 </xsl:function>
 
</xsl:stylesheet>