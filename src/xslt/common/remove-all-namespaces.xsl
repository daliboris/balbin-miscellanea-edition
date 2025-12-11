<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xml="http://www.w3.org/XML/1998/namespace"
  version="3.0">
  
  <!-- inspired by: https://mac-blog.org.ua/xslt-remove-namespace/  -->
  
  <!-- Stylesheet to remove all namespaces from a document -->
  <!-- NOTE: this will lead to attribute name clash, if an element contains
        two attributes with same local name but different namespace prefix -->
  <!-- Nodes that cannot have a namespace are copied as such -->
  
  <!-- template to copy elements -->
  
  <xsl:output method="xml" indent="yes" />
  
  <xsl:template match="*">
    <xsl:element name="{local-name()}" namespace="{namespace-uri()}">
      <xsl:apply-templates select="@* | node()"/>
    </xsl:element>
  </xsl:template>
  
  <!-- template to copy attributes -->
  <xsl:template match="@*">
    <xsl:attribute name="{local-name()}">
      <xsl:value-of select="."/>
    </xsl:attribute>
  </xsl:template>
  
  <xsl:template match="@xml:*" priority="2">
    <xsl:attribute name="{local-name()}" namespace="http://www.w3.org/XML/1998/namespace">
      <xsl:value-of select="."/>
    </xsl:attribute>
  </xsl:template>
  
  
  <!-- template to copy the rest of the nodes -->
  <xsl:template match="comment() | text() | processing-instruction()">
    <xsl:copy/>
  </xsl:template>
  
</xsl:stylesheet>