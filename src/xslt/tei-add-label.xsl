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
   <xd:p><xd:b>Created on:</xd:b> Jun 10, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:variable name="note-regex" select="'Pozn\.(\spřekl.)?\s(\p{Lu}+):\s?'"/>
 <xsl:variable name="marg-regex" select="'Marg\.:\s'"/>
 <xsl:variable name="cit-regex" select="'Cit\.:\s'"/>
 

 <xsl:mode on-no-match="shallow-copy"/>
 <xsl:output indent="yes" />
 
 <xsl:template match="tei:seg[matches(., $note-regex)]">
  <xsl:call-template name="split-element">
   <xsl:with-param name="find-text-regex" select="$note-regex"/>
  </xsl:call-template>
 </xsl:template>
 
 <xsl:template match="tei:seg[matches(., $marg-regex)]">
  <xsl:call-template name="split-element">
   <xsl:with-param name="find-text-regex" select="$marg-regex"/>
  </xsl:call-template>
 </xsl:template>
 
 <xsl:template match="tei:seg[matches(., $cit-regex)]">
  <xsl:call-template name="split-element">
   <xsl:with-param name="find-text-regex" select="$cit-regex"/>
  </xsl:call-template>
 </xsl:template>
 
 
 <xsl:template name="split-element">
  <xsl:param name="find-text-regex" />
  <xsl:analyze-string select="." regex="{$find-text-regex}">
   <xsl:matching-substring>
    <tei:label>
     <xsl:value-of select="." />
    </tei:label>
   </xsl:matching-substring>
   <xsl:non-matching-substring>
    <xsl:if test="normalize-space(.) != ''">
     <tei:seg>
      <xsl:value-of select="." />
     </tei:seg>
    </xsl:if>
   </xsl:non-matching-substring>
  </xsl:analyze-string>
 </xsl:template>
 
</xsl:stylesheet>