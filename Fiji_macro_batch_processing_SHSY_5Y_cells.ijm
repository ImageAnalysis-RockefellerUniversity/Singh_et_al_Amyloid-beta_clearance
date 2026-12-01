/****************************************************************************************************
November 23, 2026

Author: Ved P. Sharma, The Rockefeller University
		E-mail: vedsharma@gmail.com
****************************************************************************************************/
// This macro selects all the regex-defined files in a folder and 
// runs processFile() function, with user's custom code
// Any new generated images are saved in user defined folder2

run("Close All");
close("Results");
close("ROI Manager");
close("Log");

folder = getDirectory("Choose a folder to process...");
//folder2 = getDirectory("Choose a folder where you want to save the processed files...");

filePattern = ".*_PR20_bkgd.tif";
//filePattern = ".*_(PR20|Rab5).tif";
//filePattern = ".*.czi";
//filePattern = ".*.tif";

fileList = getFileList(folder);
count=0;
setBatchMode(false);

for (j=0; j<fileList.length; j++) // loop for going through the files in a folder
	if (matches(fileList[j], filePattern)) {
		count++;
		processFile();
//		if(count == 3) // stop after processing specific number of files
//			exit();
	}
print("No. of files processed: "+count);

/************************************************************************************/
function processFile() {
	currFilepath = folder+fileList[j];

// save 3 channel image as .tif
	if(false) {
		run("Bio-Formats Importer", "open=&currFilepath autoscale color_mode=Composite rois_import=[ROI manager] view=Hyperstack stack_order=XYCZT");
		wait(200);
//		open(currFilepath);

		saveTitle = replace(fileList[j], ".czi", "");
		saveAs("Tiff", folder+saveTitle);
		close();
	}

// Run macro "Remove_boundary_and_small_ROIs.ijm" and save the updated ROIs
	if(false) {
		open(currFilepath);
		roiFileName = replace(fileList[j], ".tif", "_WC_rois_manual.zip"); // Don't forget to change the threshold values in the macro below
		
		if(!File.exists(folder+roiFileName)) {
			roiFileName = replace(fileList[j], ".tif", "_WC_rois.zip");
			if(!File.exists(folder+roiFileName)) {
				print("Following file does not exist: \n"+roiFileName);
				return;
			}
		}

		roiManager("open", folder+roiFileName);
		macroPath = "/mnt/bircdata07/Collaborations/Vikas_TarakhovskyLab/Nov2026_SHSY_5Y/Remove_boundary_ROIs_small_and_big_ROIs.ijm";
		runMacro(macroPath);
		
		if(roiManager("count") > 0) {
			if(roiManager("count") == 1)
				saveTitle = replace(roiFileName, ".zip", "_clean.roi");
			else
				saveTitle = replace(roiFileName, ".zip", "_clean.zip");
			roiManager("save", folder+saveTitle);
			
		}
		else
			print("After removing boundary ROI, this image has no ROI:\n"+fileList[j]);
		run("Close All");
		close("ROI Manager");
	}

// split channels and save images
	if(false) {
		run("Bio-Formats Importer", "open=&currFilepath autoscale color_mode=Default rois_import=[ROI manager] view=Hyperstack stack_order=XYCZT");
		wait(200);
//		open(currFilepath);

		run("Split Channels");
		if(nImages != 3)
			exit("Error: Image should have four channels!");

		saveTitle = replace(fileList[j], ".czi", "_BRD2");
		saveAs("Tiff", folder+saveTitle);
		close();

		saveTitle = replace(fileList[j], ".czi", "_PR20");
		saveAs("Tiff", folder+saveTitle);
		close();

		run("Grays");
		saveTitle = replace(fileList[j], ".czi", "_DAPI");
		saveAs("Tiff", folder+saveTitle);
		close();
	}

// Subtract background
	if(false) {
		open(currFilepath);
		run("Subtract Background...", "rolling=50");
		saveTitle = replace(fileList[j], ".tif", "_bkgd");
		saveAs("Tiff", folder+saveTitle);
		close();
	}

// Measure PR20 and BRD2 intensities
	if(true) {
		if(count==1)
			run("Set Measurements...", "area mean integrated redirect=None decimal=2");

		roiManager("reset");
		open(currFilepath); // open PR20_bkgd image
		roiFilePath = replace(currFilepath, "_PR20_bkgd.tif", "_WC_rois_manual_clean.zip");
		
		if(!File.exists(roiFilePath)) {
			roiFilePath = replace(currFilepath, "_PR20_bkgd.tif", "_WC_rois_clean.zip");
			if(!File.exists(roiFilePath)) {
				print("Following file does not exist: \n"+roiFilePath);
				return;
			}
		}
		roiManager("Open", roiFilePath);
		
		roiManager("Measure");
		selectWindow("Results");
		Table.rename("Results", "PR20");
		Table.renameColumn("Area", "Area_PR20");
		Table.renameColumn("Mean", "Mean_PR20");
		Table.renameColumn("IntDen", "IntDen_PR20");
		Table.renameColumn("RawIntDen", "RawIntDen_PR20");

		BRD2FilePath = replace(currFilepath, "_PR20_bkgd.tif", "_BRD2_bkgd.tif");
		open(BRD2FilePath); // open BRD2_bkgd image
	
		roiManager("Measure");
		selectWindow("Results");
		Table.rename("Results", "BRD2");
		Table.renameColumn("Area", "Area_BRD2");
		Table.renameColumn("Mean", "Mean_BRD2");
		Table.renameColumn("IntDen", "IntDen_BRD2");
		Table.renameColumn("RawIntDen", "RawIntDen_BRD2");
		
		Area_BRD2 = Table.getColumn("Area_BRD2");
		Mean_BRD2 = Table.getColumn("Mean_BRD2");
		IntDen_BRD2 = Table.getColumn("IntDen_BRD2");
		RawIntDen_BRD2 = Table.getColumn("RawIntDen_BRD2");
		close("BRD2");
		
		selectWindow("PR20");
		Table.setColumn("Area_BRD2", Area_BRD2);
		Table.setColumn("Mean_BRD2", Mean_BRD2);
		Table.setColumn("IntDen_BRD2", IntDen_BRD2);
		Table.setColumn("RawIntDen_BRD2", RawIntDen_BRD2);
		
		saveTitle = replace(fileList[j], "_PR20_bkgd.tif", ".csv");
//		saveAs("Results", folder+saveTitle)
		Table.save(folder+saveTitle);
		run("Close All");
		close("PR20");
	}

}

