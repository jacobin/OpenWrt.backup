#!/bin/bash

###############################################################################
if  false \
    || [ ! -f "phaseVars1.txt" ] \
    || [ ! -f "phaseVars2.txt" ] \
    || [ ! -f "phaseVars3.txt" ] \
    || [ ! -f "phaseVars4.txt" ] \
    || [ ! -f "phaseVars5.txt" ] \
    || [ ! -f "phaseVars6.txt" ] \
    || [ ! -f "phaseVars7.txt" ] \
    || [ ! -f "phaseVars8.txt" ] \
    || [ ! -f "phaseVars9.txt" ] \
    || [ ! -f "phaseVarsA.txt" ] \
    || [ ! -f "phaseVarsB.txt" ] \
    || [ ! -f "phaseVarsC.txt" ] \
    || [ ! -f "phaseVarsD.txt" ] \
    || [ ! -f "phaseVarsE.txt" ] \
    || [ ! -f "phaseVarsF.txt" ] \
    ; then
    echo "Exiting because the required documents are incomplete."
    exit 1
fi

###############################################################################
./ExtractVar3DeclareP.sh    "phaseVars1.txt"    "phaseVars1.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars2.txt"    "phaseVars2.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars3.txt"    "phaseVars3.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars4.txt"    "phaseVars4.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars5.txt"    "phaseVars5.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars6.txt"    "phaseVars6.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars7.txt"    "phaseVars7.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars8.txt"    "phaseVars8.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVars9.txt"    "phaseVars9.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVarsA.txt"    "phaseVarsA.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVarsB.txt"    "phaseVarsB.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVarsC.txt"    "phaseVarsC.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVarsD.txt"    "phaseVarsD.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVarsE.txt"    "phaseVarsE.txt.varNames"
./ExtractVar3DeclareP.sh    "phaseVarsF.txt"    "phaseVarsF.txt.varNames"

###############################################################################
if  false \
    || [ ! -f "phaseVars1.txt.varNames" ] \
    || [ ! -f "phaseVars2.txt.varNames" ] \
    || [ ! -f "phaseVars3.txt.varNames" ] \
    || [ ! -f "phaseVars4.txt.varNames" ] \
    || [ ! -f "phaseVars5.txt.varNames" ] \
    || [ ! -f "phaseVars6.txt.varNames" ] \
    || [ ! -f "phaseVars7.txt.varNames" ] \
    || [ ! -f "phaseVars8.txt.varNames" ] \
    || [ ! -f "phaseVars9.txt.varNames" ] \
    || [ ! -f "phaseVarsA.txt.varNames" ] \
    || [ ! -f "phaseVarsB.txt.varNames" ] \
    || [ ! -f "phaseVarsC.txt.varNames" ] \
    || [ ! -f "phaseVarsD.txt.varNames" ] \
    || [ ! -f "phaseVarsE.txt.varNames" ] \
    || [ ! -f "phaseVarsF.txt.varNames" ] \
    ; then
    echo "Exiting because ExtractVar3DeclareP did not generate all the required files."
    exit 1
fi

###############################################################################
./FilebSubstractFilea.sh    "phaseVars2.txt.varNames"    "phaseVars1.txt.varNames"    "substract2-1.txt"
./FilebSubstractFilea.sh    "phaseVars3.txt.varNames"    "phaseVars2.txt.varNames"    "substract3-2.txt"
./FilebSubstractFilea.sh    "phaseVars4.txt.varNames"    "phaseVars3.txt.varNames"    "substract4-3.txt"
./FilebSubstractFilea.sh    "phaseVars5.txt.varNames"    "phaseVars4.txt.varNames"    "substract5-4.txt"
./FilebSubstractFilea.sh    "phaseVars6.txt.varNames"    "phaseVars5.txt.varNames"    "substract6-5.txt"
./FilebSubstractFilea.sh    "phaseVars7.txt.varNames"    "phaseVars6.txt.varNames"    "substract7-6.txt"
./FilebSubstractFilea.sh    "phaseVars8.txt.varNames"    "phaseVars7.txt.varNames"    "substract8-7.txt"
./FilebSubstractFilea.sh    "phaseVars9.txt.varNames"    "phaseVars8.txt.varNames"    "substract9-8.txt"
./FilebSubstractFilea.sh    "phaseVarsA.txt.varNames"    "phaseVars9.txt.varNames"    "substractA-9.txt"
./FilebSubstractFilea.sh    "phaseVarsB.txt.varNames"    "phaseVarsA.txt.varNames"    "substractB-A.txt"
./FilebSubstractFilea.sh    "phaseVarsC.txt.varNames"    "phaseVarsB.txt.varNames"    "substractC-B.txt"
./FilebSubstractFilea.sh    "phaseVarsD.txt.varNames"    "phaseVarsC.txt.varNames"    "substractD-C.txt"
./FilebSubstractFilea.sh    "phaseVarsE.txt.varNames"    "phaseVarsD.txt.varNames"    "substractE-D.txt"
./FilebSubstractFilea.sh    "phaseVarsF.txt.varNames"    "phaseVarsE.txt.varNames"    "substractF-E.txt"

###############################################################################
if  false \
    || [ ! -f "substract2-1.txt" ] \
    || [ ! -f "substract3-2.txt" ] \
    || [ ! -f "substract4-3.txt" ] \
    || [ ! -f "substract5-4.txt" ] \
    || [ ! -f "substract6-5.txt" ] \
    || [ ! -f "substract7-6.txt" ] \
    || [ ! -f "substract8-7.txt" ] \
    || [ ! -f "substract9-8.txt" ] \
    || [ ! -f "substractA-9.txt" ] \
    || [ ! -f "substractB-A.txt" ] \
    || [ ! -f "substractC-B.txt" ] \
    || [ ! -f "substractD-C.txt" ] \
    || [ ! -f "substractE-D.txt" ] \
    || [ ! -f "substractF-E.txt" ] \
    ; then
    echo "Failed"
    exit 1
fi

###############################################################################
exit 0

################################## END ########################################
