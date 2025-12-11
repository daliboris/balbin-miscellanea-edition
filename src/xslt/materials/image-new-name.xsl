<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:math="http://www.w3.org/2005/xpath-functions/math"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:c="http://www.w3.org/ns/xproc-step"
 exclude-result-prefixes="xs math xd c"
 version="3.0">
 <xd:doc scope="stylesheet">
  <xd:desc>
   <xd:p><xd:b>Created on:</xd:b> Jun 1, 2025</xd:p>
   <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
   <xd:p></xd:p>
  </xd:desc>
 </xd:doc>
 
 <xsl:param name="adding" as="xs:integer" />
 <xsl:param name="file-path-regex">^(file:/.*pb)(\d{4})(\.png)$</xsl:param>
 <xsl:mode on-no-match="shallow-copy"/>
 
 <xsl:template match="c:file[@full-path[matches(.,$file-path-regex)]]">
  <xsl:variable name="old-number" select="replace(@full-path, $file-path-regex, '$2')"/>
  <xsl:variable name="old-int" select="xs:integer($old-number)"/>
  <xsl:variable name="new-int" select="$old-int + $adding"/>
  <xsl:variable name="picture" select="let $nulls := for $i in (1 to string-length($old-number)) return '0' return string-join($nulls)" />
  <xsl:variable name="new-number" select="format-integer($new-int, $picture)"/>
  <xsl:copy>
   <xsl:copy-of select="@*" />
   <xsl:attribute name="new-full-path" select="replace(@full-path, $file-path-regex, '$1' || $new-number || '$3')" />
  </xsl:copy>
 </xsl:template>
 
</xsl:stylesheet>