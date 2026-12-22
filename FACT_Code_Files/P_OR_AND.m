function [P1, P2]=P_OR_AND(~,teta,var1,var2, shape1, scale1, mu1, shape2, scale2, mu2,VAR1,VAR2,labelvar1,labelvar2,No,fileLocation,mean1,mean2,sd1,sd2,time,...
    st_teta,st_shape1,st_scale1,st_mu1,st_shape2,st_scale2,st_mu2)
    design=ceil(prctile(Time,90));
    design_index=find(Time==design);
    teta=median(teta(:,design_index));
    shape1=median(shape1(:,design_index));
    scale1=median(scale1(:,design_index));
    mu1=median(mu1(:,design_index));
    shape2=median(shape2(:,design_index));
    scale2=median(scale2(:,design_index));
    mu2=median(mu2(:,design_index));

    st_teta=median(st_teta(:,design_index));
    st_shape1=median(st_shape1(:,design_index));
    st_scale1=median(st_scale1(:,design_index));
    st_mu1=median(st_mu1(:,design_index));
    st_shape2=median(st_shape2(:,design_index));
    st_scale2=median(st_scale2(:,design_index));
    st_mu2=median(st_mu2(:,design_index));
    
%% plotting NSRL for data
     f1=gevcdf((var1)',shape1,scale1,mu1);
     f2=gevcdf((var2)',shape2,scale2,mu2);
     
     [f11, f22]=meshgrid(f1,f2);
    %   for i=1:size(teta,2)
    %     joint1(i,:)=copulacdf('Frank',[f11(:) f22(:)], teta(1,i));
    % end
      
    joint1=copulacdf('Frank',[f11(:) f22(:)], teta);
    joint1_1=reshape(joint1,length(var1),length(var1));
        P11=1-joint1_1;
        P11=1-joint1_1;
        P22=1-f11-f22+joint1_1;


        RP_OR1=1./P11;
        RP_AND1=1./P22;

%% plotting SRL for data
     st_f1=gevcdf((var1)',st_shape1,st_scale1,st_mu1);
     st_f2=gevcdf((var2)',st_shape2,st_scale2,st_mu2);
     
     [st_f11, st_f22]=meshgrid(st_f1,st_f2);
    %   for i=1:size(teta,2)
    %     joint1(i,:)=copulacdf('Frank',[f11(:) f22(:)], teta(1,i));
    % end
      
    st_joint1=copulacdf('Frank',[st_f11(:) st_f22(:)], st_teta);
    st_joint1_1=reshape(st_joint1,length(var1),length(var1));
        st_P11=1-st_joint1_1;
        st_P11=1-st_joint1_1;
        st_P22=1-st_f11-st_f22+st_joint1_1;


        st_RP_OR1=1./st_P11;
        st_RP_AND1=1./st_P22;

%% plotting NSRL mesh
     F1=linspace(0,0.99,100);
      F2=linspace(0,0.99,100);
     [F11 F22]=meshgrid(sort(F1),sort(F2));
     
    joint=copulacdf('Frank',[F11(:) F22(:)], teta);
    F111=gevinv(F1,shape1,scale1,mu1).*sd1+mean1;
    F222=gevinv(F2,shape2,scale2,mu2).*sd2+mean2;
    [F1111, F2222]=meshgrid(F111,F222);
    joint_1=reshape(joint,100,100);
        P1=1-joint_1;
        P2=1-F11-F22+joint_1;


        RP_OR=1./P1;
        RP_AND=1./P2;
 %% plotting SRL mesh

        st_joint=copulacdf('Frank',[F11(:) F22(:)], teta);
    st_F111=gevinv(F1,st_shape1,st_scale1,st_mu1).*sd1+mean1;
    st_F222=gevinv(F2,st_shape2,st_scale2,st_mu2).*sd2+mean2;
    [st_F1111, st_F2222]=meshgrid(st_F111,st_F222);
    st_joint_1=reshape(st_joint,100,100);
        st_P1=1-st_joint_1;
        st_P2=1-F11-F22+st_joint_1;


        st_RP_OR=1./st_P1;
        st_RP_AND=1./st_P2;

            figure(No)
            surf(F1111,F2222,RP_OR,colormap,"FaceColor","none","EdgeColor",[1, 0.6, 0.6])
            xlim([0, max(F1111(:))]);
            ylim([0, max(F2222(:))]);
            hold on

            %  surf(st_F1111,st_F2222,st_RP_OR,colormap,"FaceColor","none","EdgeColor",[0.5, 0.5, 0.5])
            % xlim([0, max(max(st_F1111(:)),max(F1111(:)))]);
            % ylim([0, max(max(st_F2222(:)),max(F2222(:)))]);
            % hold on
            xlabel(labelvar1)
            ylabel(labelvar2)
            zlabel("Return Period (in years)")
            title("Return Period with 'OR'")
            hold on 
             plot3(VAR1,VAR2,diag(RP_OR1),"o",MarkerFaceColor="red",MarkerSize=5,MarkerEdgeColor="red")
           hold on
             plot3(VAR1,VAR2,diag(st_RP_OR1),"d",MarkerFaceColor="black",MarkerSize=5,MarkerEdgeColor="black")
             legend ("","Non-stationary RP","Stationary RP")
             legend("Location","southoutside","Orientation","horizontal")
            

            saveas(gcf, fullfile(fileLocation,sprintf('Figure_OR_%d.png', No)))
            saveas(gcf, fullfile(fileLocation,sprintf('Figure_OR_%d.fig', No)))% Save the figure as Figure_OR_No.png
            % 
            figure(No+1)
            surf(F1111,F2222,RP_AND,colormap,"FaceColor","none","EdgeColor",[1, 0.6, 0.6])
            hold on 
            xlim([0, max(F1111(:))]);
            ylim([0, max(F2222(:))]);
            xlabel(labelvar1)
            ylabel(labelvar2)
            zlabel("Return Period (in years)")
            title("Return Period with 'AND'")
            plot3(VAR1,VAR2,diag(RP_AND1),"o",MarkerFaceColor="red",MarkerSize=5,MarkerEdgeColor="red")
            hold on
            plot3(VAR1,VAR2,diag(st_RP_AND1),"d",MarkerFaceColor="black",MarkerSize=5,MarkerEdgeColor="black")
            


            legend ("","Non-stationary RP","Stationary RP")
            legend("Location","southoutside","Orientation","horizontal")
             saveas(gcf, fullfile(fileLocation,sprintf('Figure_AND_%d.png', No+1)))
            saveas(gcf, fullfile(fileLocation,sprintf('Figure_AND_%d.fig', No+1)))% Save the figure as Figure_OR_No.png
            % 
   

end