<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map"
 xmlns:fn="http://www.w3.org/2005/xpath-functions"
 exclude-result-prefixes="#all"
 version="3.0">
 <xsl:variable name="json-columns-to-xml" as="map(*)">
  <xsl:map>
   <xsl:map-entry key="'Typ'" select="'type'"/>
   <xsl:map-entry key="'Pořadí'" select="'order'"/>
   <xsl:map-entry key="'ID'" select="'id'"/>
   <xsl:map-entry key="'Edice'" select="'url'"/>
   <xsl:map-entry key="'Originál'" select="'original'"/>
   <xsl:map-entry key="'Kontext'" select="'context'"/>
   <xsl:map-entry key="'Wikidata'" select="'wikidata'"/>
   <xsl:map-entry key="'WikidataURL'" select="'wikidataURL'"/>
   <xsl:map-entry key="'WikidataID'" select="'wikidataID'"/>
   <xsl:map-entry key="'VIAF'" select="'viaf'"/>
   <xsl:map-entry key="'NK ČR AUT'" select="'nkcraut'"/>
   <xsl:map-entry key="'CAM'" select="'cam'"/>
   <xsl:map-entry key="'Další autority'" select="'authorities'"/>
   <xsl:map-entry key="'Literatura'" select="'bibliography'"/>
   <xsl:map-entry key="'Poznámka'" select="'note'"/>
   <xsl:map-entry key="'Popis'" select="'description'"/>
   <xsl:map-entry key="'Rejstřík'" select="'register'"/>
   <xsl:map-entry key="'Anotace'" select="'annotation'"/>
   <xsl:map-entry key="'Identifikátor'" select="'identifier'"/>   
  </xsl:map>
 </xsl:variable>
 
 <xsl:variable name="xml-columns-to-json" as="map(*)">
  <xsl:map>
   <xsl:map-entry key="'type'" select="'Typ'"/>
   <xsl:map-entry key="'order'" select="'Pořadí'"/>
   <xsl:map-entry key="'id'" select="'ID'"/>
   <xsl:map-entry key="'url'" select="'Edice'"/>
   <xsl:map-entry key="'original'" select="'Originál'"/>
   <xsl:map-entry key="'context'" select="'Kontext'"/>
   <xsl:map-entry key="'wikidata'" select="'Wikidata'"/>
   <xsl:map-entry key="'wikidataURL'" select="'WikidataURL'"/>
   <xsl:map-entry key="'wikidataID'" select="'WikidataID'"/>
   <xsl:map-entry key="'viaf'" select="'VIAF'"/>
   <xsl:map-entry key="'nkcraut'" select="'NK ČR AUT'"/>
   <xsl:map-entry key="'cam'" select="'CAM'"/>
   <xsl:map-entry key="'authorities'" select="'Další autority'"/>
   <xsl:map-entry key="'bibliography'" select="'Literatura'"/>
   <xsl:map-entry key="'note'" select="'Poznámka'"/>
   <xsl:map-entry key="'description'" select="'Popis'"/>
   <xsl:map-entry key="'register'" select="'Rejstřík'"/>
   <xsl:map-entry key="'annotation'" select="'Anotace'"/>
   <xsl:map-entry key="'identifier'" select="'Identifikátor'"/>
  </xsl:map>
 </xsl:variable>
</xsl:stylesheet>