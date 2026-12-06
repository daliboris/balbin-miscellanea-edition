<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:tei="http://www.tei-c.org/ns/1.0"
 xmlns="http://www.tei-c.org/ns/1.0"
 exclude-result-prefixes="xs math xd tei"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 18, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:output indent="yes" />
 <xsl:mode on-no-match="shallow-copy" name="titlePage"/>
 <xsl:mode on-no-match="shallow-copy" name="front"/>
 <xsl:mode on-no-match="shallow-copy" name="dedication"/>
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="tei:div[tei:head/tei:pb/@n='1*']">
  <xsl:variable name="end" select=".//tei:pb[@n='2*']/parent::*" />
  <tei:front>
   <tei:titlePage>
    <xsl:apply-templates mode="titlePage" select="$end/preceding-sibling::node()" />
   </tei:titlePage>
   <xsl:apply-templates select="($end, $end/following-sibling::node())" mode="front" />
  </tei:front>
 </xsl:template>
 
 <xsl:template match="tei:head" mode="titlePage">
  <tei:docTitle>
   <xsl:apply-templates mode="#current" />
  </tei:docTitle>
 </xsl:template>
 
 <xsl:template match="tei:head/tei:seg" mode="titlePage">
  <tei:titlePart><xsl:apply-templates /></tei:titlePart>
 </xsl:template>
 
 <xsl:template match="tei:p
  [not(tei:pb)]
  [preceding::tei:pb[1]
  [self::tei:pb[@n='1*']]
  ]" mode="titlePage">
  <tei:docImprint>
   <xsl:copy-of select="@*" />
   <xsl:apply-templates />
  </tei:docImprint>
 </xsl:template>
 
 <xsl:template match="tei:p[position() mod 2 = 0]" mode="front">
  <tei:epigraph>
   <tei:cit>
    <tei:quote><xsl:apply-templates /></tei:quote>
    <tei:bibl>
     <xsl:apply-templates select="following-sibling::tei:p[1]" mode="bibl" />
    </tei:bibl>
   </tei:cit>
  </tei:epigraph>
 </xsl:template>
 
 <xsl:template match="tei:p[position() mod 2 = 1]" mode="front" />
 
 <xsl:template match="tei:p" mode="bibl">
  <xsl:apply-templates />
 </xsl:template>
 
 <xsl:template match="tei:div" mode="front">
  <xsl:copy>
   <xsl:attribute name="type" select="'dedication'" />
   <xsl:apply-templates mode="dedication" />
  </xsl:copy>
 </xsl:template>
 
 <xsl:template match="tei:p[matches(normalize-space(), 'Bohuslav Balbín SJ')]" mode="dedication">
  <tei:signed><xsl:apply-templates /></tei:signed>
 </xsl:template>
 
 <xsl:template match="tei:p[starts-with(normalize-space(), 'Takové přání jsem vyslovil')]" mode="dedication">
  <tei:salute><xsl:apply-templates /></tei:salute>
 </xsl:template>
 
 <xsl:template match="tei:p[matches(normalize-space(), 'V Praze v koleji u sv. Klimenta 11. prosince 1686.')]" mode="dedication">
  <tei:dateline><xsl:apply-templates /></tei:dateline>
 </xsl:template>
 
</xsl:stylesheet>