package PrebischCompleto_Cumple_v2
  model GOOODWIN_MACRO
  
    country_CapitalGoods capitalProducerCountry_a;
    country_ConsumerGoods goodsProducerCountry_a;
    
    country_CapitalGoods capitalProducerCountry_b;
    country_ConsumerGoods goodsProducerCountry_b;
  
  equation
  
    connect(capitalProducerCountry_a.countriesConnector, goodsProducerCountry_a.countriesConnector);
    connect(capitalProducerCountry_b.countriesConnector, goodsProducerCountry_b.countriesConnector);
  
  annotation(
      experiment(StartTime = 0, StopTime = 290, Tolerance = 1e-06, Interval = 0.0220022));
end GOOODWIN_MACRO;
  
  model country_ConsumerGoods
  
    sector_ConsumerGoods sector_i(capitalDepreciationRate = 0.04,
                                capitalOutputRatio = capitalOutputRatio,
                                stockCapital(start = 15000),
                                Imports = Imports,
                                Export_demand =  capitalProducerCapacityToImport,
                                precioPoncho(start = precioPonchoStart),
                                precioTelar = precioTelarImportado,
                                v_exports = 0.02, 
                                v_precio = 0.000001);
    
    households_ConsumerGoods households_i(labourProductivity(start = labourProductivityStart),
                                         averageWage(start = averageWageStart),
                                         Population(start = populationStart),
                                         alfa = 0.00645, 
                                         tau = 0.59, 
                                         rho = 0.45, 
                                         propensitytoconsume = 1,
                                         populationderivative = 0.00150,
                                         profitPercentageDesired = 0.956);
    
    Real wageShare;
    Real employmentRate;
    Real labourProductivity;
    Real Profit;
    Real WageBill;
    Real GrossInvestment;
    Real GrossInvestment_nominal;
    Real NetInvestment;
    Real GDP;
    Real GDPfisico;
    Real LabourForce;
    Real averageWage;
    Real Population;
    Real Capital;
    Real aggregateDemand;
    Real Consumption;
    Real Income;
    Real Imports;
    Real Exports;
    Real cashStock;
    Real capitalProducerCapacityToImport;
    Real Inventory;
    Real inventoryAccumulation;
    Real inventoryAccumulation_nominal;
    Real precioTelarImportado;
    Real terminosDeIntercambio;
    Real hat_wageshare;
    Real hat_averageWage;
    Real hat_GDP;
    Real hat_GDP_Fisico;
    Real hat_employmentRate;
    Real hat_grossInvestment;
    Real hat_netInvestment;
    Real hat_stockCapital;
    Real hat_consumption;
    Real hat_exports;
    Real hat_labourProductivity;
    Real real_averageWage;
    Real profitPercentage;
    Real real_averageWageCentral;
    Real real_wageRate;
    
    connector_Countries countriesConnector;
    
    parameter Real sectorRate = 0.5, capitalOutputRatio = 4.0398, tolerance = 1e-6,exchangeRatePesosPerDolar = 1.0,
    precioPonchoStart = 2,labourProductivityStart = 45.6, averageWageStart = 4, populationStart = 147;
  
  equation
  
    connect(sector_i.firmsHouseholds, households_i.firmsHouseholds);
    
    GDPfisico = sector_i.gdp_fisico_sector;
    GDP = sector_i.gdp_sector;
    Capital = sector_i.stockCapital;
    Consumption = households_i.Consumption;
    Population = households_i.Population;
    LabourForce = households_i.LabourForce;
    employmentRate = households_i.employmentRate;
    wageShare = households_i.wageShare;
    labourProductivity = households_i.labourProductivity;
    averageWage = households_i.averageWage;
    Profit = sector_i.Profit;
    WageBill = sector_i.WageBill;
    GrossInvestment = sector_i.GrossInvestment_fisico;
    GrossInvestment_nominal = GrossInvestment * precioTelarImportado;
    NetInvestment = sector_i.NetInvestment;
    Imports = countriesConnector.capitalProducerExport  * exchangeRatePesosPerDolar;
    Exports = sector_i.ActualExports;
    cashStock = sector_i.cashStock;
    Inventory = sector_i.Inventory;
    inventoryAccumulation = sector_i.inventoryAccumulation;
    inventoryAccumulation_nominal = inventoryAccumulation * sector_i.precioPoncho;
    terminosDeIntercambio = sector_i.precioPoncho  / precioTelarImportado;
    countriesConnector.goodsProducerCapacityToImport = cashStock;
    countriesConnector.goodsProducerExport =  sector_i.ActualExports;
    capitalProducerCapacityToImport = countriesConnector.capitalProducerCapacityToImport * exchangeRatePesosPerDolar;
    precioTelarImportado = countriesConnector.precioTelar * exchangeRatePesosPerDolar;
    countriesConnector.precioPoncho = sector_i.precioPoncho;
    countriesConnector.wagePeriferico = averageWage;
    real_averageWage = averageWage/sector_i.precioPoncho;
    profitPercentage = Profit/GDP;
    real_averageWageCentral = countriesConnector.real_averageWageCentral;
    real_wageRate = real_averageWage/real_averageWageCentral;
    
  //Auxiliar
  
    hat_wageshare = der(wageShare)/wageShare;
    hat_averageWage = der(averageWage)/averageWage;
    hat_GDP = der(GDP)/GDP;
    hat_employmentRate = der(employmentRate)/employmentRate;
    hat_grossInvestment = der(GrossInvestment)/GrossInvestment;
    hat_netInvestment = der(NetInvestment)/NetInvestment;
    hat_stockCapital = der(Capital) / Capital;
    hat_consumption = der(Consumption) / Consumption;
    hat_exports = der(Exports) / Exports;
    hat_labourProductivity = der(labourProductivity) / labourProductivity;
    hat_GDP_Fisico = der(GDPfisico) / GDPfisico;
      
    
    
  //Control
  
    Income = WageBill + Profit;
    aggregateDemand = Consumption + GrossInvestment_nominal + Exports - Imports + inventoryAccumulation_nominal;
    assert(abs(Income - GDP) < tolerance, "YIB!=GDP");
    assert(abs(aggregateDemand - Income) < tolerance, "YBN!=Income");
    assert(wageShare >= 0 and wageShare <= 1, "Wage share value must be between 0 and 1");
    assert(GDP >= 0, "GDP can't be negative");
    assert(Capital >= 0, "Capital can't be negative");
    assert(Population >= 0, "Population can't be negative");
    assert(NetInvestment <= GrossInvestment, "NetInvestment can't be bigger than  GrossInvestment");
  
  end country_ConsumerGoods;
  
  model country_CapitalGoods
  
    sector_CapitalGoods sector_i(capitalDepreciationRate = 0.04,
                                capitalOutputRatio = capitalOutputRatio,
                                stockCapital(start = 17100), 
                                Export_demand = goodsProducerCapacityToImport,
                                precioTelar(start = precioTelarStart),
                                rateOfGrowthLimit = 0.4);
    
    households_CapitalGoods households_i(labourProductivity(start = labourProductivityStart),
                                        averageWage(start = averageWageStart),
                                        Population(start = populationStart),
                                        alfa = 0.001,
                                        tau = 0.75, 
                                        rho = 0.25, 
                                        propensitytoconsume = 1,
                                        populationderivative = 0.0039,
                                        percentageOfImports = sectorRate,
                                        Imports = Imports,
                                        precioPoncho = precioPonchoImportado);
  
    Real wageShare;
    Real employmentRate;
    Real labourProductivity;
    Real Profit;
    Real WageBill;
    Real GrossInvestment;
    Real NetInvestment;
    Real GDP;
    Real GDPfisico;
    Real LabourForce;
    Real averageWage;
    Real Population;
    Real Capital;
    Real Income;
    Real Consumption;
    Real aggregateDemand;
    Real Imports;
    Real goodsProducerCapacityToImport;
    Real Inventory;
    Real inventoryAccumulation;
    Real Exports;
    Real hat_wageshare;
    Real hat_averageWage;
    Real hat_GDP;
    Real hat_employmentRate;
    Real hat_grossInvestment;
    Real hat_netInvestment;
    Real hat_stockCapital;
    Real hat_consumption;
    Real hat_exports;
    Real hat_labourProductivity;
    Real hat_GDP_Fisico;
    Real terminosDeIntercambio;
    Real precioPonchoImportado;
    Real wageRate;
    Real real_averageWage;
    Real hat_real_averageWage;
    Real hat_CapitalcapacitytoImport;
    Real GrossInvestment_nominal;
    Real inventoryAccumulation_nominal;
    
    
    connector_Countries countriesConnector;
    
    parameter Real sectorRate = 0.5, capitalOutputRatio = 1.317, tolerance = 1e-6,exchangeRatePesosPerDolar = 1.0,
    precioTelarStart = 2 ,labourProductivityStart = 33.075, averageWageStart = 15, populationStart = 525;
  
  equation
  
    connect(sector_i.firmsHouseholds, households_i.firmsHouseholds);
  
    GDP = sector_i.gdp_sector;
    GDPfisico = sector_i.gdp_fisico_sector;
    Capital = sector_i.stockCapital;
    Consumption = households_i.Consumption;
    Population = households_i.Population;
    LabourForce = households_i.LabourForce;
    employmentRate = households_i.employmentRate;
    wageShare = households_i.wageShare;
    labourProductivity = households_i.labourProductivity;
    averageWage = households_i.averageWage;
    Profit = sector_i.Profit;
    WageBill = sector_i.WageBill;
    Inventory = sector_i.Inventory;
    inventoryAccumulation = sector_i.inventoryAccumulation;
    inventoryAccumulation_nominal = inventoryAccumulation * sector_i.precioTelar;
    GrossInvestment = sector_i.GrossInvestment_fisico;
    GrossInvestment_nominal = sector_i.GrossInvestment_nominal;
    NetInvestment = sector_i.NetInvestment;
    Exports = sector_i.ActualExports;
    Imports = countriesConnector.goodsProducerExport / exchangeRatePesosPerDolar;
    precioPonchoImportado = countriesConnector.precioPoncho / exchangeRatePesosPerDolar;
    goodsProducerCapacityToImport = countriesConnector.goodsProducerCapacityToImport / exchangeRatePesosPerDolar;
    countriesConnector.capitalProducerCapacityToImport = households_i.cashStock;
    countriesConnector.capitalProducerExport = sector_i.ActualExports;
    countriesConnector.precioTelar = sector_i.precioTelar;
    terminosDeIntercambio = precioPonchoImportado / sector_i.precioTelar;
    wageRate = countriesConnector.wagePeriferico/averageWage;
    real_averageWage = averageWage/precioPonchoImportado;
    countriesConnector.real_averageWageCentral = real_averageWage;
    
  //Auxiliar
  
    hat_wageshare = der(wageShare)/wageShare;
    hat_averageWage = der(averageWage)/averageWage;
    hat_GDP = der(GDP)/GDP;
    hat_employmentRate = der(employmentRate)/employmentRate;
    hat_grossInvestment = der(GrossInvestment)/GrossInvestment;
    hat_netInvestment = der(NetInvestment)/NetInvestment;
    hat_stockCapital = der(Capital) / Capital;
    hat_consumption = der(Consumption) / Consumption;
    hat_exports = der(Exports) / Exports;
    hat_labourProductivity = der(labourProductivity) / labourProductivity;
    hat_GDP_Fisico = der(GDPfisico) / GDPfisico;
    hat_real_averageWage = der(real_averageWage) / real_averageWage;
    hat_CapitalcapacitytoImport = der(households_i.cashStock)/households_i.cashStock;
    
  //Control
  
    Income = WageBill + Profit;
    aggregateDemand = Consumption + GrossInvestment_nominal  + Exports - Imports + inventoryAccumulation_nominal;
    assert(abs(Income - GDP) < tolerance, "YIB!=GDP");
    assert(abs(aggregateDemand - Income) < tolerance, "YBN!=Income");
    assert(wageShare >= 0 and wageShare <= 1, "Wage share value must be between 0 and 1");
    assert(GDP >= 0, "GDP can't be negative");
    assert(Capital >= 0, "Capital can't be negative");
    assert(Population >= 0, "Population can't be negative");
    assert(NetInvestment <= GrossInvestment, "NetInvestment can't be bigger than  GrossInvestment");
    
    
  end country_CapitalGoods;
  
  model sector_CapitalGoods
    
    Real gdp_sector;
    Real gdp_fisico_sector;
    Real Profit;
    Real WageBill;
    Real GrossInvestment_fisico;
    Real NetInvestment;
    Real stockCapital(start = 3000);
    Real Inventory(start = 1300);
    Real ActualExports;
    Real Export_demand;
    Real Export_supply;
    Real depreciated_Capital;
    Real cashStock(start = 2000);
    Real inventoryAccumulation;
    Real rateOfGrowth;
    Real precioTelar;
    Real labourCost;
    Real ActualExports_fisico;
    Real GrossInvestment_nominal;
    Real hat_labourCost;
    Real hat_labourProductivity;
    Real Production;
    
    
    parameter Real capitalDepreciationRate = 0.06,capitalOutputRatio = 2, exchangeRatePesosPerDolar = 1.0, rateOfGrowthLimit = 0.4, InventoryFlowConstant = 1;
    
    connector_FirmsHouseholds firmsHouseholds;
    
  equation
    
    
    gdp_fisico_sector = pseudoMin( stockCapital / capitalOutputRatio , firmsHouseholds.Population * firmsHouseholds.labourProductivity);
    gdp_sector = gdp_fisico_sector * precioTelar;
    
    Profit = gdp_sector - WageBill;
    WageBill = firmsHouseholds.averageWage * firmsHouseholds.LabourForce;
    
    depreciated_Capital = capitalDepreciationRate*stockCapital;
    rateOfGrowth = 0.9 - (firmsHouseholds.wageShare * 0.8 - rateOfGrowthLimit);
    GrossInvestment_fisico = pseudoMin(Inventory / InventoryFlowConstant, rateOfGrowth*(depreciated_Capital));
    NetInvestment = GrossInvestment_fisico - depreciated_Capital;
    
    Export_supply = (Inventory / InventoryFlowConstant - GrossInvestment_fisico) * precioTelar;
    ActualExports = pseudoMin(Export_supply, Export_demand);
    
    der(stockCapital) = NetInvestment;
    
    ActualExports_fisico = ActualExports / precioTelar;
    
    Production = gdp_fisico_sector;
    
    inventoryAccumulation = Production - GrossInvestment_fisico  - ActualExports_fisico;
    
    der(Inventory) = inventoryAccumulation;
    
    GrossInvestment_nominal = GrossInvestment_fisico * precioTelar;
    
    der(cashStock) = ActualExports - GrossInvestment_nominal;
    
    labourCost = firmsHouseholds.averageWage / precioTelar;
    hat_labourCost = der(labourCost)/labourCost;
    hat_labourProductivity = der(firmsHouseholds.labourProductivity) / firmsHouseholds.labourProductivity;
    
    der(precioTelar) = (hat_labourCost - hat_labourProductivity) * precioTelar;
    
    firmsHouseholds.gdp_sector = gdp_sector;
    firmsHouseholds.gdp_fisico_sector = gdp_fisico_sector;
    firmsHouseholds.WageBill = WageBill;
    firmsHouseholds.Profit = Profit;
    
  end sector_CapitalGoods;
  
  model sector_ConsumerGoods
    
    Real gdp_sector;
    Real gdp_fisico_sector;
    Real Profit;
    Real WageBill;
    Real GrossInvestment_fisico;
    Real NetInvestment;
    Real stockCapital(start = 3000);
    Real cashStock(start = 3000);
    Real Imports;
    Real Export_demand;
    Real Export_supply;
    Real ActualExports;
    Real Inventory(start = 2000);
    Real inventoryAccumulation;
    Real precioPoncho;
    Real precioTelar;
    Real real_averageWage;
    Real gdp_desired(start = 100);
    Real exports_desired(start = 100);
    Real gdp_fisico_sector_limit;
    Real depreciated_Capital;
    Real gdp_desired_fisico;
    Real Consumption_fisico;
    Real ActualExports_fisico;
    Real Production;
   
    
    parameter Real capitalDepreciationRate = 0.06,capitalOutputRatio = 2, exchangeRatePesosPerDolar = 1.0, v_exports = 0.02, v_precio = 0.000001, InventoryFlowConstant = 1;
    
    connector_FirmsHouseholds firmsHouseholds;
    
  equation
    
    der(exports_desired) = v_exports * (Export_demand - ActualExports);
    gdp_desired = exports_desired + firmsHouseholds.Consumption;
    gdp_fisico_sector_limit = pseudoMin((stockCapital / capitalOutputRatio), firmsHouseholds.Population * firmsHouseholds.labourProductivity);
    gdp_desired_fisico = gdp_desired / precioPoncho;
    gdp_fisico_sector = pseudoMin(gdp_fisico_sector_limit, gdp_desired_fisico);
    gdp_sector = gdp_fisico_sector * precioPoncho;
    
    Profit = gdp_sector - WageBill;
    WageBill = firmsHouseholds.averageWage * firmsHouseholds.LabourForce;
    
    Export_supply = Inventory * InventoryFlowConstant * precioPoncho;
    ActualExports = pseudoMin(Export_supply, Export_demand);
    
    GrossInvestment_fisico = Imports / precioTelar;
    depreciated_Capital = capitalDepreciationRate * stockCapital; 
    NetInvestment = GrossInvestment_fisico - depreciated_Capital; 
    
    der(stockCapital) = NetInvestment;
    
    Consumption_fisico = firmsHouseholds.Consumption / precioPoncho;
    ActualExports_fisico = ActualExports / precioPoncho;
    
    Production = gdp_fisico_sector;
    
    inventoryAccumulation = Production - Consumption_fisico - ActualExports_fisico;
    der(Inventory) = inventoryAccumulation;
    der(cashStock) = ActualExports - Imports;
    
    real_averageWage = firmsHouseholds.averageWage/precioPoncho;
    
    der(precioPoncho) = v_precio * (Export_demand - Inventory * precioPoncho);
    
    firmsHouseholds.gdp_sector = gdp_sector;
    firmsHouseholds.gdp_fisico_sector = gdp_fisico_sector;
    firmsHouseholds.WageBill = WageBill;
    firmsHouseholds.Profit = Profit;
    firmsHouseholds.precioPoncho = precioPoncho;
    
  end sector_ConsumerGoods;
  
  model households_CapitalGoods
    
    Real wageShare;
    Real labourProductivity(start = 8000);
    Real averageWage(start = 0.1);
    Real LabourForce;
    Real employmentRate;
    Real Population(start = 75);
    Real Consumption;
    Real Imports;
    Real percentageOfImports;
    Real cashStock(start = 3150);
    Real precioPoncho(start = 1);
    
    parameter Real alfa = 0.02, tau = 0.9, rho = 1, propensitytoconsume = 1,populationderivative = 0.01,exchangeRatePesosPerDolar = 1.0;
    
    connector_FirmsHouseholds firmsHouseholds;
  
  equation
  
    Consumption = Imports ;
    wageShare = firmsHouseholds.WageBill/firmsHouseholds.gdp_sector;
    LabourForce = firmsHouseholds.gdp_fisico_sector / labourProductivity;
    employmentRate = LabourForce/Population;
    
    der(labourProductivity) = alfa*labourProductivity;
    der(averageWage) = rho*(employmentRate - tau)*averageWage;
    
    
    der(Population) = populationderivative*Population;
    der(cashStock) = firmsHouseholds.WageBill - Consumption;
    
    firmsHouseholds.averageWage = averageWage;
    firmsHouseholds.LabourForce = LabourForce;
    firmsHouseholds.Consumption = Consumption;
    firmsHouseholds.labourProductivity = labourProductivity;
    firmsHouseholds.Population = Population;
    firmsHouseholds.wageShare = wageShare;
    firmsHouseholds.precioPoncho = precioPoncho;
    
  end households_CapitalGoods;
  
model households_ConsumerGoods
  
  Real wageShare;
  Real labourProductivity(start = 8000);
  Real averageWage(start = 0.000001);
  Real LabourForce;
  Real employmentRate;
  Real Population(start = 75);
  Real Consumption;
  Real cashStock(start = 100);
  Real desiredProfit;
  
  parameter Real alfa = 0.02, tau = 0.8, rho = 1, propensitytoconsume = 1,populationderivative = 0.01, profitPercentageDesired = 0.956;
  
  connector_FirmsHouseholds firmsHouseholds;

equation
  
  Consumption = propensitytoconsume * firmsHouseholds.WageBill;
  LabourForce = firmsHouseholds.gdp_fisico_sector / labourProductivity;
  employmentRate = LabourForce/Population;
  desiredProfit = firmsHouseholds.gdp_sector * profitPercentageDesired;
  wageShare = 1 - profitPercentageDesired;
  averageWage = (wageShare) * firmsHouseholds.gdp_sector / LabourForce;
  
  der(labourProductivity) = alfa*labourProductivity;
  der(Population) = populationderivative * Population;
  der(cashStock) = firmsHouseholds.WageBill - Consumption;
  
  firmsHouseholds.Population = Population;
  firmsHouseholds.averageWage = averageWage;
  firmsHouseholds.LabourForce = LabourForce;
  firmsHouseholds.Consumption = Consumption;
  firmsHouseholds.labourProductivity = labourProductivity;
  firmsHouseholds.wageShare = wageShare;

  
end households_ConsumerGoods;
  
  connector connector_FirmsHouseholds
    Real averageWage;
    Real LabourForce;
    Real WageBill;
    Real gdp_sector;
    Real gdp_fisico_sector;
    Real Profit;
    Real Consumption;
    Real labourProductivity;
    Real Population;
    Real wageShare;
    Real precioPoncho;
  end connector_FirmsHouseholds;
  
  connector connector_Countries
    Real goodsProducerExport;
    Real goodsProducerCapacityToImport;
    Real capitalProducerCapacityToImport;
    Real capitalProducerExport;
    Real precioTelar;
    Real precioPoncho;
    Real wagePeriferico;
    Real real_averageWageCentral;
  end connector_Countries;

  function sigmoid
    input Real x;
    input Real numerator = 1;
    input Real a_denominator = 1;
    input Real exp_b = 1;
    input Real exp_c = 0;
    input Real offset = 0;
    output Real result;
  algorithm
    result := offset + numerator/(a_denominator + exp(exp_b*x + exp_c));
    if result < 0.02 then
      result := 0;
    end if;
    if result > 0.98 then
      result := 1;
    end if;
  end sigmoid;

  function sigmoid_continuous
    input Real x;
    input Real numerator = 1;
    input Real a_denominator = 1;
    input Real exp_b = 1;
    input Real exp_c = 0;
    input Real offset = 0;
    output Real result;
  algorithm
    result := offset + numerator/(a_denominator + exp(exp_b*x + exp_c));
  end sigmoid_continuous;

  function pseudoHeaviside
    input Real x;
    output Real result;
  algorithm
    result := sigmoid(x = x, exp_b = -1000000000);
  //exp_b cercano a infinito
  end pseudoHeaviside;

  function pseudoMin
    input Real x1;
    input Real x2;
    output Real result;
  algorithm
    result := x1*pseudoHeaviside(x2 - x1) + x2*pseudoHeaviside(x1 - x2);
  end pseudoMin;

  function pseudoMax
    input Real x1;
    input Real x2;
    output Real result;
  algorithm
    result := x1*pseudoHeaviside(x1 - x2) + x2*pseudoHeaviside(x2 - x1);
  end pseudoMax;
end PrebischCompleto_Cumple_v2;
