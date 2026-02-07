clc; close all; clear;

% fixed motor parameters
Ke = 0.01;    % back-emf constant
Km = 0.01;    % torque constant
J  = 0.01;    % rotor inertia
Kd = 0.1;     % viscous damping

% parameter values to sweep
R_values = [1 1.1 1.2];
L_values = [0.05 0.25 0.5];
V_values = [1.0 1.2 1.5];

% plotting setup
colors = lines(numel(L_values));     % color corresponds to L
lineStyles = {'-','--',':'};         % line style corresponds to V

% time vector
t = linspace(0,5,2000);

%%
% all plots together

% current response 

figure;
for iR = 1:numel(R_values)

    R = R_values(iR);
    subplot(1,3,iR); hold on; grid on;

    legendEntries = {};

    for iL = 1:numel(L_values) %correlates with each l values 

        L = L_values(iL);

        % state-space model
        A = [-R/L   -Ke/L;
              Km/J  -Kd/J];
        B = [1/L; 0];
        C = [1 0;0 1]; % used to track both staes
        D = [0; 0];

        sys_ss = ss(A,B,C,D);

        for iV = 1:numel(V_values) 

            V = V_values(iV);
            u = V * ones(size(t)); %step response

            y = lsim(sys_ss,u,t);
            i = y(:,1);     % armature current

            plot(t,i, ...
                'Color',colors(iL,:), ...
                'LineStyle',lineStyles{iV}, ...
                'LineWidth',1.5);

            legendEntries{end+1} = sprintf('L=%.2g, V=%.1f',L,V);
        end
    end

   %labels
    xlabel('Time (s)','FontWeight','bold')
    ylabel('Current i(t) (A)','FontWeight','bold')
    title(sprintf('R = %.2g',R))
    legend(legendEntries,'Location','bestoutside')
    hold off
end
sgtitle('Armature Current Responses');

% Torque response 
figure;
for iR = 1:numel(R_values)

    R = R_values(iR);
    subplot(1,3,iR); hold on; grid on;

    legendEntries = {};

% Same process is repeated for torque and phase plot as above 
    for iL = 1:numel(L_values)

        L = L_values(iL);

        A = [-R/L   -Ke/L;
              Km/J  -Kd/J];
        B = [1/L; 0];
        C = [1 0; 0 1];
        D = [0; 0];

        sys_ss = ss(A,B,C,D);

        for iV = 1:numel(V_values)

            V = V_values(iV);
            u = V * ones(size(t));

            y = lsim(sys_ss,u,t);
            tau = Km * y(:,1);   % motor torque

            plot(t,tau, ...
                'Color',colors(iL,:), ...
                'LineStyle',lineStyles{iV}, ...
                'LineWidth',1.5);

            legendEntries{end+1} = sprintf('L=%.2g, V=%.1f',L,V);
        end
    end

    xlabel('Time (s)','FontWeight','bold')
    ylabel('Torque (N·m)','FontWeight','bold')
    title(sprintf('R = %.2g',R))
    legend(legendEntries,'Location','bestoutside')
    hold off
end
sgtitle('Motor Torque Responses');

%phase-plane plots
figure;
for iR = 1:numel(R_values)

    R = R_values(iR);
    subplot(1,3,iR); hold on; grid on;

    legendEntries = {};

    for iL = 1:numel(L_values)

        L = L_values(iL);

        A = [-R/L   -Ke/L;
              Km/J  -Kd/J];
        B = [1/L; 0];
        C = eye(2);
        D = [0; 0];

        sys_ss = ss(A,B,C,D);

        for iV = 1:numel(V_values)

            V = V_values(iV);
            u = V * ones(size(t));

            y = lsim(sys_ss,u,t);
            i = y(:,1);
            w = y(:,2);

            plot(w,i, ...
                'Color',colors(iL,:), ...
                'LineStyle',lineStyles{iV}, ...
                'LineWidth',1.5);

            legendEntries{end+1} = sprintf('L=%.2g, V=%.1f',L,V);
        end
    end

    xlabel('\omega(t) (rad/s)','FontWeight','bold')
    ylabel('i(t) (A)','FontWeight','bold')
    title(sprintf('Phase Plane: R = %.2g',R))
    legend(legendEntries,'Location','bestoutside')
    hold off
end
sgtitle('Phase-Plane Plots');

%% 
% Seperate resistances

for iR = 1:numel(R_values)

    R = R_values(iR);

    % current response
    figure;
    for iV = 1:numel(V_values)

        V = V_values(iV);
        subplot(1,3,iV); hold on; grid on;

        for iL = 1:numel(L_values)

            L = L_values(iL);

            A = [-R/L   -Ke/L;
                  Km/J  -Kd/J];
            B = [1/L; 0];
            C = [1 0; 0 1];
            D = [0; 0];

            sys_ss = ss(A,B,C,D);

            u = V * ones(size(t));
            y = lsim(sys_ss,u,t);

            plot(t,y(:,1),'Color',colors(iL,:),'LineWidth',1.5);
        end

        xlabel('Time (s)','FontWeight','bold')
        ylabel('Current i(t) (A)','FontWeight','bold')
        title(sprintf('V = %.1f',V))
        legend('L = 0.05','L = 0.25','L = 0.5','Location','best')
        hold off
    end
    sgtitle(sprintf('Armature Current for R = %.2g',R))

    % Torque response
    figure;
    for iV = 1:numel(V_values)

        V = V_values(iV);
        subplot(1,3,iV); hold on; grid on;

        for iL = 1:numel(L_values)

            L = L_values(iL);

            A = [-R/L   -Ke/L;
                  Km/J  -Kd/J];
            B = [1/L; 0];
            C = [1 0; 0 1];
            D = [0; 0];

            sys_ss = ss(A,B,C,D);

            u = V * ones(size(t));
            y = lsim(sys_ss,u,t);

            plot(t,Km*y(:,1),'Color',colors(iL,:),'LineWidth',1.5);
        end

        xlabel('Time (s)','FontWeight','bold')
        ylabel('Torque (N·m)','FontWeight','bold')
        title(sprintf('V = %.1f',V))
        legend('L = 0.05','L = 0.25','L = 0.5','Location','best')
        hold off
    end
    sgtitle(sprintf('Motor Torque for R = %.2g',R))

    %Phase-plane plots
    figure;
    for iV = 1:numel(V_values)

        V = V_values(iV);
        subplot(1,3,iV); hold on; grid on;

        for iL = 1:numel(L_values)

            L = L_values(iL);

            A = [-R/L   -Ke/L;
                  Km/J  -Kd/J];
            B = [1/L; 0];
            C = [1 0; 0 1];
            D = [0; 0];

            sys_ss = ss(A,B,C,D);

            u = V * ones(size(t));
            y = lsim(sys_ss,u,t);

            plot(y(:,2),y(:,1),'Color',colors(iL,:),'LineWidth',1.5);
        end

        xlabel('\omega(t) (rad/s)','FontWeight','bold')
        ylabel('i(t) (A)','FontWeight','bold')
        title(sprintf('V = %.1f',V))
        legend('L = 0.05','L = 0.25','L = 0.5','Location','best')
        hold off
    end
    sgtitle(sprintf('Phase-Plane for R = %.2g',R))

end
